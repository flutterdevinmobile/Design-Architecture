/// The cache for the free-room search (P08): cache-aside in Redis, with a TTL and a version.
///
/// PostgreSQL is the source of truth. Redis keeps copies of search answers for 30 seconds.
/// Booking and cancelling never read the cache.
library;

import 'dart:async';
import 'dart:io';

import 'package:redis/redis.dart' show Command, RedisConnection;

const ttlSeconds = 30;
const versionKey = 'availability:version';

// P12c: the longest the cache is given to connect, and to answer one command. package:redis has no
// timeouts and no retries of its own, so a cache that stops answering fails here within 2 seconds, as
// the broker does, and a booking never waits long for the search cache.
const cacheTimeout = Duration(seconds: 2);

// The three Redis commands the cache uses: GET, SET with a time to live, and INCR.
abstract interface class KeyValueStore {
  // Returns null when the key is missing.
  Future<String?> get(String key);

  Future<void> set(String key, String value, int ttlSeconds);

  Future<void> increment(String key);
}

/// The cache could not do what it was asked: no connection could be opened, it broke, no reply came
/// within [cacheTimeout], or the reply was an error. package:redis fails in several shapes - a
/// SocketException, a StateError, a plain String, a RedisError - and they all become this one.
class CacheUnavailable implements Exception {
  CacheUnavailable(this.cause);

  final Object cause;

  @override
  String toString() => 'CacheUnavailable: $cause';
}

// The three commands, sent to Redis over one connection, opened by the first command that needs it.
// P12c: after any failure the connection is dropped, so the next command opens a new one - a cache
// that was stopped and started again is simply found again - and no command waits in a queue meanwhile.
class RedisKeyValueStore implements KeyValueStore {
  // Where the cache is. Nothing connects until the first command.
  RedisKeyValueStore(this._host, this._port);

  final String _host;
  final int _port;
  // The connection, or the connecting that every command arriving meanwhile shares. Null before the
  // first command and after a failure.
  Future<Command>? _connection;

  // Redis answers GET with the text, or with null when the key is missing.
  @override
  Future<String?> get(String key) async => await _send(['GET', key]) as String?;

  @override
  Future<void> set(String key, String value, int ttlSeconds) async {
    await _send(['SET', key, value, 'EX', '$ttlSeconds']);
  }

  @override
  Future<void> increment(String key) async {
    await _send(['INCR', key]);
  }

  // Asked once when the app starts, so it stops there if Redis is not running.
  Future<void> ping() async {
    await _send(['PING']);
  }

  // One command, awaited at once: a Future that fails while nothing listens to it is an uncaught
  // error, and an uncaught error stops a Dart program.
  Future<Object?> _send(List<Object> command) async {
    final connection = _connection ??= _connect();
    try {
      return await (await connection).send_object(command).timeout(cacheTimeout);
    } catch (error) {
      _drop(connection);
      throw CacheUnavailable(error);
    }
  }

  Future<Command> _connect() async => RedisConnection()
      .connectWithSocket(await Socket.connect(_host, _port, timeout: cacheTimeout));

  // Forgets a connection that failed - unless a later command has already replaced it - and closes it
  // without waiting for it: a broken socket has nothing left to say.
  void _drop(Future<Command> failed) {
    if (identical(_connection, failed)) _connection = null;
    failed.then((redis) => redis.get_connection().close()).ignore();
  }
}

// Copies of search answers: the free room numbers for one stay, such as "R7,R8".
class AvailabilityCache {
  AvailabilityCache(this._store);

  final KeyValueStore _store;

  Future<String> key(String checkIn, String checkOut) async {
    // The version is part of the key, so raising it makes every older copy unreachable.
    final version = await _store.get(versionKey) ?? '0';
    return 'availability:v$version:$checkIn:$checkOut';
  }

  Future<String?> get(String key) => _store.get(key);

  Future<void> set(String key, String roomNumbers) => _store.set(key, roomNumbers, ttlSeconds);

  // A booking or a cancellation changed what is free: every cached search is now out of date.
  Future<void> invalidate() => _store.increment(versionKey);
}
