#!/usr/bin/env bash
# Test check-coverage.sh (BUG-034): lcov lớn hơn bộ đệm pipe không làm file có trong báo cáo bị liệt là thiếu.
# Dùng: bash scripts/ci/check-coverage.test.sh
set -u
script="$(cd "$(dirname "$0")" && pwd)/check-coverage.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work" || exit 2
git init -q . && git config core.autocrlf false

mkdir -p lib/features/trip_create lib/features/profile
for i in $(seq 1 300); do echo "// $i" > "lib/f$i.dart"; done
echo "// a" > lib/features/trip_create/a.dart
echo "// b" > lib/features/profile/b.dart
git add lib

# Mỗi file 200 dòng DA ⇒ lcov ~500 KB, lớn hơn bộ đệm pipe.
da=$(seq 1 200 | sed 's/.*/DA:&,1/')
make_lcov() { # đầu ra, file bỏ khỏi lcov ("" = không bỏ), kiểu dấu phân cách (unix|win)
  : > "$1"
  for f in $(git ls-files 'lib/*.dart'); do
    [ "$f" = "$2" ] && continue
    p="$f"
    [ "$3" = win ] && p="${f//\//\\}"
    printf 'SF:%s\n%s\nLF:200\nLH:200\nend_of_record\n' "$p" "$da" >> "$1"
  done
}

fail=0
pass() { echo "ok   $1"; }
bad() { echo "FAIL $1"; echo "$2" | head -5 | sed 's/^/     /'; fail=1; }
missing_lines() { echo "$1" | sed -n '/^Không có trong báo cáo coverage:/,$p' | sed 1d; }

make_lcov all.info "" unix
out=$(bash "$script" all.info 2>&1); code=$?
if [ "$code" -eq 0 ] && [ -z "$(missing_lines "$out")" ]; then pass "AC1 đủ file, lcov lớn: không liệt file thiếu"
else bad "AC1 đủ file, lcov lớn: không liệt file thiếu (exit=$code)" "$(missing_lines "$out")"; fi

make_lcov one.info "lib/f150.dart" unix
out=$(bash "$script" one.info 2>&1); code=$?
got=$(missing_lines "$out")
if [ "$code" -eq 0 ] && [ "$got" = "  lib/f150.dart" ]; then pass "AC2 thiếu một file: liệt đúng file đó"
else bad "AC2 thiếu một file: liệt đúng file đó (exit=$code)" "$got"; fi

make_lcov win.info "" win
out=$(bash "$script" win.info 2>&1); code=$?
if [ "$code" -eq 0 ] && [ -z "$(missing_lines "$out")" ]; then pass "AC3 đường dẫn kiểu Windows: không liệt file thiếu"
else bad "AC3 đường dẫn kiểu Windows: không liệt file thiếu (exit=$code)" "$(missing_lines "$out")"; fi

out=$(bash "$script" all.info 2>&1)
if echo "$out" | grep -qF "Toàn hệ: 100.0% (60400/60400 dòng, ngưỡng 70%)" \
  && echo "$out" | grep -qF "Tạo chuyến đi: 100.0% (200/200 dòng, ngưỡng 85%)" \
  && echo "$out" | grep -qF "Hồ sơ và xoá tài khoản: 100.0% (200/200 dòng, ngưỡng 85%)"; then pass "AC4 ba dòng ngưỡng giữ nguyên"
else bad "AC4 ba dòng ngưỡng giữ nguyên" "$out"; fi

printf 'SF:lib/f1.dart\nDA:1,0\nDA:2,1\nLF:2\nLH:1\nend_of_record\n' > low.info
bash "$script" low.info > /dev/null 2>&1; code=$?
if [ "$code" -eq 1 ]; then pass "AC4 dưới ngưỡng: thoát mã 1"; else bad "AC4 dưới ngưỡng: thoát mã 1" "exit=$code"; fi

exit "$fail"
