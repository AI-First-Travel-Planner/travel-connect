import { test } from 'node:test';
import assert from 'node:assert/strict';
import { parseApiDocs, scanDartApi, mergeRoutes, parseChecklist, resolveTemplate, workIds, workOfCommit, buildWork, auditWork, openBlockers } from './lib.mjs';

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

test('scanDartApi nhận hằng trỏ sang hằng khác', () => {
  const src = `
class SavedPaths {
  static const _base = '/api/app/v1/community/me/saved';
  static const list = _base;
}
class SavedApi {
  Future list() => _client.getEnvelope(SavedPaths.list, query: {});
}`;
  assert.deepEqual(scanDartApi(src).map((c) => `${c.m} ${c.p}`), ['GET community/me/saved']);
});

test('scanDartApi lấy đường dẫn từ nơi gọi khi method nhận tham số `String path`', () => {
  const src = `
class SafetyPaths {
  static const _base = '/api/app/v1/community';
  static String hiddenPost(String postId) => '$_base/hidden-posts/\${Uri.encodeComponent(postId)}';
  static String unused(String id) => '$_base/unused/\${Uri.encodeComponent(id)}';
}
class SafetyApi {
  Future set(String path, bool on) =>
      on ? _client.put<void>(path, parse: (_) {}) : _client.delete<void>(path, parse: (_) {});
}`;
  const callers = 'await _api.set(SafetyPaths.hiddenPost(id), on);';
  assert.deepEqual(scanDartApi(src, '', callers).map((c) => `${c.m} ${c.p}`), ['PUT community/hidden-posts/{}', 'DELETE community/hidden-posts/{}']);
  assert.deepEqual(scanDartApi(src), []);
});

test('scanDartApi lấy đường dẫn từ nơi gọi trong cùng file, không lẫn với biến cục bộ `path`', () => {
  const src = `
class ChatPaths {
  static const contacts = '/api/app/v1/chat/contacts';
  static String heart(String id) => '$contacts/\${Uri.encodeComponent(id)}/heart';
}
class ChatApi {
  Future contacts() => _page(ChatPaths.contacts, limit: 1);
  Future _page<T>(
    String path, {
    required T Function(Map<String, dynamic> json) parse,
  }) => _client.getEnvelope(path);
  Future setHeart(String id, bool on) {
    final path = ChatPaths.heart(id);
    return on ? _client.put(path) : _client.delete(path);
  }
}`;
  assert.deepEqual(scanDartApi(src).map((c) => `${c.m} ${c.p}`), ['GET chat/contacts', 'PUT chat/contacts/{}/heart', 'DELETE chat/contacts/{}/heart']);
});

test('scanDartApi điền đối số là chuỗi cố định và nhận đường dẫn viết thẳng ở lời gọi', () => {
  const src = `
class TripPaths {
  static const _base = '/api/app/v1/trip/invitations';
  static String invitation(String id, String action) => '$_base/\${Uri.encodeComponent(id)}/$action';
}
class TripApi {
  static const _posts = '/api/app/v1/community/posts';
  Future accept(String id) => _client.postWithoutIdempotency(TripPaths.invitation(id, 'accept'), parse: _parse);
  Future decline(String id) => _client.postWithoutIdempotency(
        TripPaths.invitation(id, 'decline'),
      );
  Future remove(String postId) => _client.delete('$_posts/$postId', parse: (_) {});
}`;
  assert.deepEqual(scanDartApi(src).map((c) => `${c.m} ${c.p}`), ['POST trip/invitations/{}/accept', 'POST trip/invitations/{}/decline', 'DELETE community/posts/{}']);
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

test('workIds mở rộng danh sách và khoảng số', () => {
  assert.deepEqual(workIds('TASK-011, 103 · TASK-031 → 086 → 087'), ['TASK-011', 'TASK-103', 'TASK-031', 'TASK-086', 'TASK-087']);
  assert.deepEqual(workIds('TASK-089 đến 092'), ['TASK-089', 'TASK-090', 'TASK-091', 'TASK-092']);
  assert.deepEqual(workIds('BUG-005, 27/12 và B-20'), ['BUG-005']);
});

test('workOfCommit chỉ nhận feat của TASK và fix của BUG', () => {
  assert.deepEqual(workOfCommit('(app) feat(TASK-089 đến 091): bốn màn'), ['TASK-089', 'TASK-090', 'TASK-091']);
  assert.deepEqual(workOfCommit('fix(BUG-007): bỏ hàng thẻ'), ['BUG-007']);
  assert.deepEqual(workOfCommit('docs(TASK-123): journal phiếu'), []);
  assert.deepEqual(workOfCommit('fix(TASK-011): sửa sau review'), []);
  assert.deepEqual(workOfCommit('spec(TASK-125): phiếu, không phải feat(TASK-125)'), []);
});

test('buildWork: đã vào main, đang làm, mới có phiếu', () => {
  const work = buildWork({
    tickets: [
      { id: 'TASK-119', title: '# TASK-119: RD-06 hiện loại quán (F-58)' },
      { id: 'TASK-086', title: '# TASK-086: RD-56 — Bản đồ' },
      { id: 'TASK-109', title: '# TASK-109: Nối cộng đồng — RD-60' },
      { id: 'TASK-123', title: '# TASK-123: RD-65 tối ưu' },
      { id: 'BUG-007', title: '# BUG-007 — RD-05 bỏ hàng thẻ' },
    ],
    merged: ['feat(TASK-119): a', 'fix(BUG-007): b'],
    unmerged: ['feat(TASK-086): c', 'docs(TASK-123): d'],
    branches: ['app/feat/task-109', 'origin/app/feat/task-119', 'app/docs/task-123-phieu'],
  });
  assert.deepEqual(work.map((w) => `${w.id} ${w.st}`), ['TASK-086 wip', 'TASK-109 wip', 'TASK-119 done', 'TASK-123 todo', 'BUG-007 done']);
  assert.equal(work[2].name, 'RD-06 hiện loại quán (F-58)');
  assert.deepEqual([work[2].rd, work[2].f], [['RD-06'], ['F-58']]);
});

test('openBlockers bỏ dòng đã đóng', () => {
  const md = ['| B-25 | EXT | 27/12 | Thiếu | RD-65 | Sang | Mở · chờ |', '| B-03 | DEC | 23/10 | Cũ | FL-01 | TL | Đóng 25/12 · xong |'].join('\n');
  assert.deepEqual(openBlockers(md), ['B-25']);
});

test('auditWork báo phiếu chưa ghi, việc đã xong còn treo, số phiếu không có, blocker chưa ghi', () => {
  const work = [
    { id: 'TASK-119', st: 'done' },
    { id: 'TASK-120', st: 'todo' },
    { id: 'TASK-123', st: 'todo' },
    { id: 'BUG-030', st: 'todo' },
  ];
  const jobs = [
    { id: 'J1', t: 'Quán ăn', task: 'TASK-119' },
    { id: 'J2', t: 'Sửa lịch', task: 'TASK-119, TASK-120' },
    { id: 'J3', t: 'Lạ', task: 'TASK-999' },
  ];
  assert.deepEqual(auditWork({ work, jobs, text: 'TASK-119, 120 · B-20', blockers: ['B-20', 'B-25'] }), [
    'TASK-123 chưa có trên checklist hoặc data.mjs.',
    'J1 "Quán ăn" đã vào main hết (TASK-119), gỡ khỏi JOBS và cập nhật màn, mã F.',
    'J3 "Lạ" nhắc TASK-999 nhưng không có phiếu.',
    'B-25 đang mở ở BLOCKERS.md nhưng chưa có trên checklist hoặc data.mjs.',
  ]);
});
