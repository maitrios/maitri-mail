#!/bin/sh
# Focus the Mail window on whichever workspace it is on. A window that is still
# mapping is waited for, so a fresh open lands focused too.
attempts=${MAITRI_MAIL_FOCUS_ATTEMPTS:-6}
delay=${MAITRI_MAIL_FOCUS_DELAY:-0.15}

i=0
while [ "$i" -lt "$attempts" ]; do
  address=$(hyprctl clients -j 2>/dev/null |
    jq -r 'first(.[] | select(.class == "org.quickshell" and .title == "Mail")).address // empty' 2>/dev/null)
  if [ -n "$address" ]; then
    hyprctl dispatch "hl.dsp.focus({ window = \"address:$address\" })" >/dev/null 2>&1 ||
      hyprctl dispatch focuswindow "address:$address" >/dev/null 2>&1
    exit 0
  fi
  i=$((i + 1))
  sleep "$delay"
done
exit 0
