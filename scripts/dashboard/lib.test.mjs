import { test } from 'node:test';
import assert from 'node:assert/strict';
import { parseApiDocs, scanDartApi, mergeRoutes, parseChecklist, resolveTemplate } from './lib.mjs';

test('parseApiDocs chỉ lấy route có tiền tố app và 5 method', () => {
  const doc = {
    paths: {
      '/api/app/v1/trip/trips': { get: {}, post: {}, parameters: [] },
      '/api/app/v1/trip/trips/{tripId}': { delete: {} },
      '/api/admin/v1/x': { get: {} },
    },
  };
  assert.deepEqual(parseApiDocs(doc), [
    { m: 'GET', p: 'trip/trips' },
    { m: 'POST', p: 'trip/trips' },
    { m: 'DELETE', p: 'trip/trips/{tripId}' },
  ]);
});

test('resolveTemplate thay hằng, hàm và biến', () => {
  const names = new Map([
    ['_base', '/api/app/v1/community'],
    ['like', "$_base/posts/${Uri.encodeComponent(postId)}/like"],
    ['itinerary', '/api/app/v1/itinerary/trips/$tripId/itinerary'],
    ['activities', '${itinerary(tripId)}/activities'],
  ]);
  assert.equal(resolveTemplate(names.get('like'), names), '/api/app/v1/community/posts/{}/like');
  assert.equal(resolveTemplate(names.get('activities'), names), '/api/app/v1/itinerary/trips/{}/itinerary/activities');
});

test('scanDartApi nhận lớp Paths, hằng cùng file, biến cục bộ và tên method mở rộng', () => {
  const src = `
class FeedPaths {
  static const _base = '/api/app/v1/community';
  static const feed = '$_base/feed';
  static String like(String postId) => '$_base/posts/\${Uri.encodeComponent(postId)}/like';
}
class FeedApi {
  Future a() => _client.getEnvelope(FeedPaths.feed, query: {});
  Future b(bool liked, String postId) {
    final path = FeedPaths.like(postId);
    return liked ? _client.put(path, parse: p) : _client.delete(path, parse: p);
  }
  Future c() => _client.postWithoutIdempotency(
        FeedPaths.feed,
      );
  Future d() => _client.put<void>(FeedPaths.like(id), parse: (_) {});
}`;
  assert.deepEqual(
    scanDartApi(src, 'f.dart').map((c) => `${c.m} ${c.p}`),
    ['GET community/feed', 'PUT community/posts/{}/like', 'DELETE community/posts/{}/like', 'POST community/feed', 'PUT community/posts/{}/like'],
  );
});

test('scanDartApi dùng hằng `path` cùng lớp khi không có biến cục bộ', () => {
  const src = `
class NotificationSettingsApi {
  static const path = '/api/app/v1/notification/settings';
  Future fetch() => _client.get(path, parse: _parse);
  Future save(Map changes) => _client.patch(path, body: changes, parse: _parse);
}`;
  assert.deepEqual(scanDartApi(src).map((c) => `${c.m} ${c.p}`), ['GET notification/settings', 'PATCH notification/settings']);
});

test('mergeRoutes đánh dấu đã gọi, chưa gắn màn và route staging chưa có', () => {
  const staging = [
    { m: 'GET', p: 'trip/trips/{tripId}' },
    { m: 'DELETE', p: 'trip/trips/{tripId}' },
  ];
  const calls = [
    { m: 'GET', p: 'trip/trips/{}', file: 'a.dart' },
    { m: 'POST', p: 'itinerary/trips/{}/itinerary/activities', file: 'b.dart' },
  ];
  const use = { 'GET trip/trips/{tripId}': 'RD-31', 'POST itinerary/trips/{tripId}/itinerary/activities': 'RD-18 · B-20' };
  assert.deepEqual(mergeRoutes(staging, calls, use), [
    { m: 'GET', p: 'trip/trips/{tripId}', dom: 'trip', st: 'called', use: 'RD-31', fresh: false },
    { m: 'DELETE', p: 'trip/trips/{tripId}', dom: 'trip', st: 'none', use: '', fresh: true },
    { m: 'POST', p: 'itinerary/trips/{tripId}/itinerary/activities', dom: 'itinerary', st: 'missing', use: 'RD-18 · B-20', fresh: false },
  ]);
});

test('parseChecklist đọc mã F, mức, ghi chú và nhóm', () => {
  const md = [
    '## 1. Tài khoản và hồ sơ (FL-01 đến FL-15)',
    '- [x] **F-01** Đăng ký · Must · TASK-011, 103',
    '- [ ] **F-13** Dùng khi mất mạng · Should · Chờ ADR-AP',
    '- [ ] **F-99** Không có mức',
  ].join('\n');
  assert.deepEqual(parseChecklist(md), [
    { id: 'F-01', name: 'Đăng ký', mo: 'Must', done: true, note: 'TASK-011, 103', sec: 'Tài khoản và hồ sơ' },
    { id: 'F-13', name: 'Dùng khi mất mạng', mo: 'Should', done: false, note: 'Chờ ADR-AP', sec: 'Tài khoản và hồ sơ' },
    { id: 'F-99', name: 'Không có mức', mo: '', done: false, note: '', sec: 'Tài khoản và hồ sơ' },
  ]);
});
