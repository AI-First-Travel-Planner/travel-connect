#!/bin/bash
# STUB — cảnh báo, không chặn (exit 0). Theo bản fallback SpecFlow v1.7 của hiu-specs; thay khi có bản official.
# Cảnh báo khi Edit/Write đụng specs/ (submodule travel-spec, chỉ đọc) ngoài flow spec.
if echo "$CLAUDE_FILE_PATHS" | grep -qE "(^|[/\])specs[/\]"; then
  echo "⚠️ Đang sửa file trong specs/ — repo code KHÔNG sửa spec: mở PR ở travel-spec (/task-write, /new-spec, fix Type B). Phiếu task đã ship: tạo phiếu mới (NEW-FEATURE-WORKFLOW §2.1)."
fi
exit 0
