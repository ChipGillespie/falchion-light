#!/bin/bash
set -euo pipefail
source_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
rule=/etc/udev/rules.d/70-falchion-light.rules
if [[ -e "$rule" ]]; then
  if cmp -s "$source_dir/70-falchion-light.rules" "$rule"; then
    echo "$rule is already up to date"
  elif grep -q 'falchion-light\|Falchion RX Low Profile' "$rule"; then
    echo "Updating existing falchion-light rule $rule (backup: $rule.bak)"
    cp -- "$rule" "$rule.bak"
  else
    echo "Refusing to overwrite unrelated existing $rule" >&2
    exit 1
  fi
fi
install -m 0644 "$source_dir/70-falchion-light.rules" "$rule"
udevadm control --reload-rules
udevadm trigger --action=change --subsystem-match=hidraw --property-match=ID_VENDOR_ID=0b05 --property-match=ID_MODEL_ID=1b04 --property-match=ID_USB_INTERFACE_NUM=01
udevadm trigger --action=change --subsystem-match=hidraw --property-match=ID_VENDOR_ID=0b05 --property-match=ID_MODEL_ID=1ace --property-match=ID_USB_INTERFACE_NUM=02
udevadm settle --timeout=5
