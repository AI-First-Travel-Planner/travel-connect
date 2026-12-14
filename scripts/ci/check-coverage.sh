#!/usr/bin/env bash
# Ngưỡng coverage dòng theo rule 02: ≥70% toàn hệ · ≥85% luồng tạo chuyến đi và xoá tài khoản.
# Dùng: flutter test --coverage && bash scripts/ci/check-coverage.sh [lcov.info]
set -euo pipefail
lcov="${1:-coverage/lcov.info}"
[ -f "$lcov" ] || { echo "Không thấy $lcov: chạy flutter test --coverage trước."; exit 2; }
fail=0

check() { # nhãn, mẫu đường dẫn, ngưỡng
  awk -F: -v label="$1" -v re="$2" -v min="$3" '
    { gsub(/\\/, "/"); sub(/\r$/, "") }
    /^SF:/ { on = ($0 ~ re) }
    on && /^LF:/ { found += $2 }
    on && /^LH:/ { hit += $2 }
    END {
      if (!found) { print label ": chưa có mã, bỏ qua"; exit 0 }
      pct = 100 * hit / found
      printf "%s: %.1f%% (%d/%d dòng, ngưỡng %d%%)\n", label, pct, hit, found, min
      exit (pct < min)
    }' "$lcov" || fail=1
}

check "Toàn hệ" "lib/" 70
check "Tạo chuyến đi" "lib/features/trip_create/" 85
check "Hồ sơ và xoá tài khoản" "lib/features/profile/" 85

# File chưa test nào import thì không vào lcov, nên không bị tính: liệt kê ra để thấy.
missing=$(for f in $(git ls-files 'lib/*.dart'); do tr '\\' '/' < "$lcov" | grep -qF "$f" || echo "  $f"; done)
[ -z "$missing" ] || { echo "Không có trong báo cáo coverage:"; echo "$missing"; }
exit "$fail"
