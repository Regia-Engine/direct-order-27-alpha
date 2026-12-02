#!/usr/bin/env bash
# Update/autolaunch tests for install.sh + the do27 command. CPU only, scratch HOME, no game
# (a stub run.sh writes a marker), no window (zenity and notify-send are stubs), no GPU and no
# package manager (vulkaninfo and pacman are stubs). Run it on the test rig, or on any box:
#   run_tests.sh WORKTREE [OLD_INSTALL_SH]      (OLD_INSTALL_SH: the v0.1.1 installer, to test its old do27 command)
# Everything lives under $T (default /srv/fast2/do27/update_test; set T= elsewhere, for example
# T=/media/Working-Storage/DO27/scratch/update_test); the real ~ and ~/.config/DO27 are never touched.
# PORT (default 8101) is the mirror's, on 127.0.0.1. Processes are stopped by their own PID (killpat).
set -u
WT=$(cd "$1" && pwd); OLD=${2:-}
T=${T:-/srv/fast2/do27/update_test}; PORT=${PORT:-8101}; RATE=${RATE:-500000}
M=http://127.0.0.1:$PORT
HERE=$WT/tests/update_autolaunch
pass=0; fail=0
want() { [ -z "${ONLY:-}" ] || [[ " $ONLY " == *" $1 "* ]]; }
ok()  { echo "PASS  $*"; pass=$((pass + 1)); }
bad() { echo "FAIL  $*"; fail=$((fail + 1)); }
check() { if eval "$2"; then ok "$1"; else bad "$1   [$2]"; fi; }
# Stop what this test started, by PID: every pattern below is unique to $T or to the mirror's URL.
killpat() { local p; for p in $(pgrep -f -- "$1" 2>/dev/null); do kill -9 "$p" 2>/dev/null || true; done; }
SERVER_PAT="serve.py $T/mirror"
server_stop() { killpat "$SERVER_PAT"; sleep 0.5; }
server_start() { setsid -f python3 -I "$HERE/serve.py" "$T/mirror" "$PORT" "$RATE" >>"$T/logs/server.log" 2>&1; sleep 1; }

# Guard: the real HOME must stay untouched (every player below has its own scratch HOME).
real_stamp() { stat -c %Y "$REAL_HOME/.local/bin/do27" "$REAL_HOME/.local/share/applications/do27-alpha.desktop" "$REAL_HOME/.local/share/do27-alpha" "$REAL_HOME/.local/share/do27-alpha/LICENSE-ALPHA.txt" 2>&1; }
REAL_HOME=$HOME; stamp0=$(real_stamp)
server_stop
rm -rf "$T"; mkdir -p "$T/mirror/assets" "$T/stubs" "$T/logs"
# Stubs: zenity logs what the progress window would show; notify-send logs notifications.
cat > "$T/stubs/zenity" <<'S'
#!/usr/bin/env bash
echo "zenity $*" >> "$STUBLOG"
case " $* " in *" --progress "*) while IFS= read -r l; do echo "progress: $l" >> "$STUBLOG"; done ;; esac
S
cat > "$T/stubs/notify-send" <<'S'
#!/usr/bin/env bash
echo "notify $*" >> "$STUBLOG"
S
# vulkaninfo: one discrete card with 12 GB, in both output shapes the installer reads (--summary
# and the full listing), so no real graphics driver is asked.
printf '%s\n' '#!/usr/bin/env bash' 'cat <<EOF' 'GPU0:' \
  $'\tdeviceType        = PHYSICAL_DEVICE_TYPE_DISCRETE_GPU' \
  $'\tdeviceName        = NVIDIA GeForce RTX 5080' \
  $'\tmemoryHeaps[0]:' \
  $'\t\tsize = 12884901888 (0x300000000) (12.00 GiB)' \
  $'\t\tMEMORY_HEAP_DEVICE_LOCAL_BIT' 'EOF' > "$T/stubs/vulkaninfo"
# pacman: every package the installer asks about is already there (no sudo, no network).
printf '%s\n' '#!/usr/bin/env bash' 'exit 0' > "$T/stubs/pacman"
chmod +x "$T/stubs/"*
mkdir -p "$T/stubs2"; cp "$T/stubs/notify-send" "$T/stubs/vulkaninfo" "$T/stubs/pacman" "$T/stubs2/"   # a PATH with notify-send but no zenity
cp "$WT/install.sh" "$T/mirror/install.sh"
server_start
python3 -I "$HERE/mkmirror.py" "$T/mirror" "$M" publish v0.1.0 || exit 1

# env for a fresh scratch player: no tty (setsid), a "display" so the zenity path is chosen.
# WAYLAND_DISPLAY is always cleared: with DISPLAY= that is "no display" on a Wayland desktop too.
new_home() {  # new_home NAME
  H=$T/$1; rm -rf "$H"; mkdir -p "$H"; : > "$T/logs/$1.stub"
}
runp() { # runp NAME CMD...  : run as that player, no terminal
  local n=$1; shift
  env HOME=$T/$n XDG_CACHE_HOME=$T/$n/.cache XDG_CONFIG_HOME=$T/$n/.config WAYLAND_DISPLAY= PATH=$T/stubs:$PATH STUBLOG=$T/logs/$n.stub \
      DISPLAY=:99 DO27_ALPHA_MIRROR=$M "$@"
}
install_as() { # install_as NAME INSTALLER   (fresh install of the published release, terminal-less, text mode)
  runp "$1" DO27_TIER=low DO27_SKIP_PREPARE=1 DO27_AUTOUPDATE=1 DO27_UI=none bash "$2" </dev/null >"$T/logs/$1.install" 2>&1
}
# The tester's install line itself (a terminal, not the do27 command): DO27_AUTOUPDATE is unset.
install_line() { # install_line NAME INSTALLER
  runp "$1" DO27_TIER=low DO27_SKIP_PREPARE=1 DO27_UI=none bash "$2" </dev/null >"$T/logs/$1.line" 2>&1
}
launch() { # launch NAME [extra env]  : the app-menu start of the do27 command
  local n=$1; shift
  setsid -f env HOME=$T/$n XDG_CACHE_HOME=$T/$n/.cache XDG_CONFIG_HOME=$T/$n/.config WAYLAND_DISPLAY= PATH=$T/stubs:$PATH STUBLOG=$T/logs/$n.stub DISPLAY=:99 "$@" \
    "$T/$n/.local/bin/do27" </dev/null >>"$T/logs/$n.out" 2>&1
}
waitfor() { local i; for i in $(seq 1 "$2"); do eval "$1" && return 0; sleep 1; done; return 1; }
cnt() { local c; c=$(grep -c "$1" "$2" 2>/dev/null) || true; echo "${c:-0}"; }
starts() { cnt '^started' "$T/$1/game-started.marker"; }
plays() { cnt '^started [^ ]* args= ' "$T/$1/game-started.marker"; }   # the game, not `run.sh preflight`
ver() { cat "$T/$1/.local/share/do27-alpha/VERSION" 2>/dev/null; }

echo "== setup: install v0.1.0 with the NEW installer (writes the new do27 command)"
new_home new; install_as new "$T/mirror/install.sh"
check "v0.1.0 installed" '[ "$(ver new)" = v0.1.0 ]'
check "new wrapper written" 'grep -q "wrapper 2" $T/new/.local/bin/do27'

python3 -I "$HERE/mkmirror.py" "$T/mirror" "$M" publish v0.1.1 || exit 1
: > "$T/mirror/requests.log"

if want T1; then
echo "== T1: app-menu start (no tty): update runs with progress, then the game starts by itself"
launch new
check "game started after the update" 'waitfor "[ \$(starts new) -ge 1 ]" 90'
check "exactly one game start" '[ "$(starts new)" = 1 ]'
check "VERSION is v0.1.1" '[ "$(ver new)" = v0.1.1 ]'
check "progress window showed part n of N" 'grep -q "progress: # Updating to v0.1.1: part 3 of 5" $T/logs/new.stub'
check "progress window showed the size and an estimate" 'grep -Eq "progress: # .*part [0-9] of 5, (downloading|unpacking) \([0-9.]+ MB of [0-9.]+ MB(, (about|under) )?" $T/logs/new.stub'
check "progress percent rose to 100" 'grep -q "^progress: 100" $T/logs/new.stub'
check "done notice shown" 'grep -q "Update done, starting Direct Order 27" $T/logs/new.stub'
check "the game did not inherit the lock fd (9)" '! grep -E "^[0-9 ]*\b9\b" <(grep -v started $T/new/game-started.marker) >/dev/null'
check "only the 5 changed parts were requested" '[ "$(grep -c "^/assets/.*zst -" $T/mirror/requests.log)" = 5 ]'
check "update.progress removed" '[ ! -e $T/new/.local/share/do27-alpha/update.progress ]'
check "lock free after the game started" 'flock -n $T/new/.local/share/do27-alpha/update.lock true'
check "the next start does not update again" 'launch new; waitfor "[ \$(starts new) -ge 2 ]" 20'

fi
rewind() {  # rewind NAME : a v0.1.0 player (installed from a v0.1.0 mirror state)
  python3 -I "$HERE/mkmirror.py" "$T/mirror" "$M" publish v0.1.0 >/dev/null
  # the v0.1.0 release is the latest again only while installing
  new_home "$1"; install_as "$1" "$2"
  python3 -I "$HERE/mkmirror.py" "$T/mirror" "$M" publish v0.1.1 >/dev/null
}
if want T2; then
echo "== T2: kill -9 midway, start again: resumes (no re-download of finished parts)"
rewind kill "$T/mirror/install.sh"
: > "$T/mirror/requests.log"
launch kill
waitfor 'grep -q "Part 3 of 5" $T/kill/.local/share/do27-alpha/update.log 2>/dev/null' 90
sleep 2
pg=$(pgrep -f "$T/kill/.local/bin/do27" | head -1)
killpat "$T/kill/.local/share/do27-alpha/.install"; killpat "$T/kill/.local/bin/do27"; killpat "curl.*$M/"; killpat "bash $T/kill/.local/share/do27-alpha/.install"
sleep 1
check "killed: still v0.1.0 and no game start yet" '[ "$(ver kill)" = v0.1.0 ] && [ "$(starts kill)" = 0 ]'
inst_before=$(ls $T/kill/.local/share/do27-alpha/chunks | wc -l)
check "killed: finished parts are on disk (state + download dir)" '[ -d $T/kill/.local/share/do27-alpha/.download ]'
: > "$T/mirror/requests.log"
launch kill
check "resumed: game started" 'waitfor "[ \$(starts kill) -ge 1 ]" 90'
check "resumed: VERSION is v0.1.1" '[ "$(ver kill)" = v0.1.1 ]'
check "resumed: says it carries on" 'grep -q "Carrying on:" $T/kill/.local/share/do27-alpha/update.log'
check "resumed: numbering continues of 5" 'grep -q "Part [34] of 5" $T/kill/.local/share/do27-alpha/update.log && ! grep -q "of 2\b" $T/kill/.local/share/do27-alpha/update.log'
n=$(grep -c "^/assets/.*zst" "$T/mirror/requests.log")
check "resumed: fewer than 5 parts requested again ($n)" '[ "$n" -lt 5 ]'
check "resumed: a partial part continued with a Range request" 'grep -q "^/assets/.*zst bytes=[1-9]" $T/mirror/requests.log || [ "$n" -le 3 ]'

fi
if want T3; then
echo "== T3: double click while updating takes the lock"
rewind dbl "$T/mirror/install.sh"
launch dbl
waitfor 'grep -q "Part 2 of 5" $T/dbl/.local/share/do27-alpha/update.log 2>/dev/null' 90
launch dbl
sleep 3
check "second click: Already updating (part n of 5)" 'grep -Eq "Already updating \(part [0-9] of 5\)" $T/logs/dbl.out $T/logs/dbl.stub'
check "second click started no game while updating" '[ "$(starts dbl)" = 0 ]'
check "one download only (every part requested once)" '[ "$(grep "^/assets/.*zst -" $T/mirror/requests.log | sort | uniq -d | wc -l)" = 0 ]'
check "first update finishes and starts exactly one game" 'waitfor "[ \$(starts dbl) -ge 1 ]" 90 && sleep 2 && [ "$(starts dbl)" = 1 ]'

fi
if want T4; then
echo "== T4: failed update (server down) still starts the installed game"
rewind fail "$T/mirror/install.sh"
: > "$T/mirror/requests.log"
server_stop       # the next start cannot reach the mirror
launch fail
check "offline: the installed version starts" 'waitfor "[ \$(starts fail) -ge 1 ]" 40'
check "offline: still v0.1.0" '[ "$(ver fail)" = v0.1.0 ]'
server_start
echo "-- failure mid-update: serve a part with a wrong body"
rewind fail2 "$T/mirror/install.sh"
f=$(ls $T/mirror/assets/c1-*.tar.zst | head -1); ls $T/mirror/assets/c1-* | wc -l >/dev/null
for f in $(sed -n 's/.*"name": "\(\(c[0-9]\|core\)-[0-9a-f]*.tar.zst\)".*/\1/p' $T/mirror/latest.json); do cp "$T/mirror/assets/$f" "$T/mirror/assets/$f.good"; head -c 1000 /dev/urandom > "$T/mirror/assets/$f"; done
launch fail2
check "damaged part: the installed v0.1.0 still starts" 'waitfor "[ \$(starts fail2) -ge 1 ]" 60'
check "damaged part (nothing replaced yet): no update.mixed marker" '[ ! -e $T/fail2/.local/share/do27-alpha/update.mixed ]'
check "damaged part: failure said plainly" 'grep -Eq "damaged|The update (failed|stopped)" $T/logs/fail2.stub $T/logs/fail2.out'
for f in $(sed -n 's/.*"name": "\(\(c[0-9]\|core\)-[0-9a-f]*.tar.zst\)".*/\1/p' $T/mirror/latest.json); do mv -f "$T/mirror/assets/$f.good" "$T/mirror/assets/$f"; done

fi
if want T7; then
echo "== T7: update stopped after some parts were replaced (two builds mixed): the game is NOT started; it carries on at the next start"
rewind mix "$T/mirror/install.sh"
launch mix
waitfor 'grep -q "Part 3 of 5" $T/mix/.local/share/do27-alpha/update.log 2>/dev/null' 90
sleep 2
killpat "$T/mix/.local/bin/do27"; killpat "bash $T/mix/.local/share/do27-alpha/.install"; killpat "curl.*$M/"
sleep 1
check "mixed: marker update.mixed exists (v0.1.1)" '[ "$(cat $T/mix/.local/share/do27-alpha/update.mixed 2>/dev/null)" = v0.1.1 ]'
server_stop       # the next start cannot finish the update
launch mix
sleep 8
check "mixed: the game was not started" '[ "$(starts mix)" = 0 ]'
check "mixed: said plainly" 'grep -q "The update to v0.1.1 did not finish. Start Direct Order 27 again to continue it (it picks up where it stopped)." $T/logs/mix.stub $T/logs/mix.out'
check "mixed: VERSION still v0.1.0" '[ "$(ver mix)" = v0.1.0 ]'
server_start
launch mix
check "mixed: next start (server back) finishes and starts the game" 'waitfor "[ \$(starts mix) -ge 1 ]" 90 && [ "$(ver mix)" = v0.1.1 ]'
check "mixed: marker cleared" '[ ! -e $T/mix/.local/share/do27-alpha/update.mixed ]'
check "mixed: exactly one game" 'sleep 2; [ "$(starts mix)" = 1 ]'
echo "-- mixed, failure inside install.sh (last part damaged): game not started either"
rewind mix2 "$T/mirror/install.sh"
last=$(sed -n 's/.*"name": "\(c[0-9]-[0-9a-f]*.tar.zst\)".*/\1/p' $T/mirror/latest.json | tail -1)
cp "$T/mirror/assets/$last" "$T/mirror/assets/$last.good"; head -c 1000 /dev/urandom > "$T/mirror/assets/$last"
launch mix2
sleep 25
check "mixed2: game not started after a failure past the first replaced part" '[ "$(starts mix2)" = 0 ] && [ -f $T/mix2/.local/share/do27-alpha/update.mixed ]'
check "mixed2: said plainly" 'grep -q "did not finish. Start Direct Order 27 again" $T/logs/mix2.stub $T/logs/mix2.out'
mv -f "$T/mirror/assets/$last.good" "$T/mirror/assets/$last"
launch mix2
check "mixed2: after the part is fixed the next start finishes and starts" 'waitfor "[ \$(starts mix2) -ge 1 ]" 90 && [ "$(ver mix2)" = v0.1.1 ]'
fi
if want T6; then
  echo "== T6: no zenity / no display: notifications with a replace id; and a real terminal: the plain text"
  rewind six "$T/mirror/install.sh"
  launch six DISPLAY= PATH=$T/stubs2:/usr/bin:/bin
  check "notify: game started" 'waitfor "[ \$(starts six) -ge 1 ]" 90'
  check "notify: per-part notifications with the replace hint" 'grep -q "^notify -a Direct Order 27 -h string:x-canonical-private-synchronous:do27-update Direct Order 27 Updating to v0.1.1: part" $T/logs/six.stub'
  check "notify: done notice" 'grep -q "Update done, starting Direct Order 27" $T/logs/six.stub'
  rewind tty "$T/mirror/install.sh"
  script -qec "env HOME=$T/tty XDG_CACHE_HOME=$T/tty/.cache XDG_CONFIG_HOME=$T/tty/.config WAYLAND_DISPLAY= PATH=$T/stubs:$PATH STUBLOG=$T/logs/tty.stub DISPLAY=:99 $T/tty/.local/bin/do27" /dev/null </dev/null >"$T/logs/tty.out" 2>&1
  check "terminal: game started" '[ "$(starts tty)" = 1 ]'
  check "terminal: curl progress bar and part lines kept" 'grep -q "Part 1 of 5" $T/logs/tty.out && grep -q "####" $T/logs/tty.out'
  check "terminal: no zenity window" '! grep -q "^zenity" $T/logs/tty.stub 2>/dev/null'
fi

if [ -n "$OLD" ] && want T5; then
  echo "== T5: a player whose do27 command came from the OLD installer"
  new_home old
  # the old installer is served as the mirror's install.sh only for the initial install
  cp "$OLD" "$T/mirror/install.sh"
  python3 -I "$HERE/mkmirror.py" "$T/mirror" "$M" publish v0.1.0 >/dev/null
  install_as old "$T/mirror/install.sh"
  cp "$WT/install.sh" "$T/mirror/install.sh"
  python3 -I "$HERE/mkmirror.py" "$T/mirror" "$M" publish v0.1.1 >/dev/null
  check "old wrapper in place" '! grep -q "wrapper 2" $T/old/.local/bin/do27 && grep -q DO27_AUTOUPDATE $T/old/.local/bin/do27'
  : > "$T/mirror/requests.log"
  launch old
  check "old wrapper: update done and game started" 'waitfor "[ \$(starts old) -ge 1 ]" 90'
  check "old wrapper: VERSION v0.1.1" '[ "$(ver old)" = v0.1.1 ]'
  check "old wrapper: progress window + done notice" 'grep -q "progress: # Updating to v0.1.1: part" $T/logs/old.stub && grep -q "Update done, starting" $T/logs/old.stub'
  echo "-- old wrapper double click"
  new_home old2; cp "$OLD" "$T/mirror/install.sh"
  python3 -I "$HERE/mkmirror.py" "$T/mirror" "$M" publish v0.1.0 >/dev/null
  install_as old2 "$T/mirror/install.sh"
  cp "$WT/install.sh" "$T/mirror/install.sh"
  python3 -I "$HERE/mkmirror.py" "$T/mirror" "$M" publish v0.1.1 >/dev/null
  launch old2
  waitfor 'grep -q "Part 2 of 5" $T/old2/.local/share/do27-alpha/update.log 2>/dev/null' 90
  launch old2
  sleep 3
  check "old wrapper double click: Already updating" 'grep -Eq "Already updating \(part [0-9] of 5\)" $T/logs/old2.out $T/logs/old2.stub'
  check "old wrapper double click: no game while updating" '[ "$(starts old2)" = 0 ]'
  check "old wrapper double click: first update still finishes with one game" 'waitfor "[ \$(starts old2) -ge 1 ]" 90 && sleep 2 && [ "$(starts old2)" = 1 ] && [ "$(ver old2)" = v0.1.1 ]'
fi

if want T8; then
  echo "== T8: an install whose do27 command points at a repository that answers 404 (deleted): the game still starts, nothing updates; the NEW install line over it replaces the build, keeps key.map and the profile, and re-points the command"
  # The player state the installer must keep, and leftovers only the old build had.
  player_keys() {  # player_keys NAME : the settings file and the alpha username
    local h=$T/$1/.config/DO27; mkdir -p "$h" "$T/$1/.local/share/do27/profile"
    printf 'preset = "default_qwerty"\ninput.throttle_up = "W"\nvideo.fov = 110\n' > "$h/key.map"
    printf 'TestPlayer\n' > "$T/$1/.local/share/do27/profile/username"
  }
  old_leftovers() {  # old_leftovers NAME : a file only the old build had, and a half-applied update that never finished
    local d=$T/$1/.local/share/do27-alpha; mkdir -p "$d/game/data" "$d/.download"
    printf 'old\n' > "$d/game/data/old-only.bin"
    printf 'v0.0.9\n' > "$d/update.mixed"
    printf 'v0.0.9\t3\t99\n' > "$d/.download/plan"
    printf 'part\n' > "$d/.download/0000000000000000000000000000000000000000000000000000000000000000.tar.zst"
  }
  dead_api() { sed -i -e "s#^API=.*#API=\"$M/deleted-repo/latest.json\"#" -e "s#^RAW=.*#RAW=\"$M/deleted-repo\"#" "$T/$1/.local/bin/do27"; }
  rewind v14 "$T/mirror/install.sh"      # "v0.1.4": installed by the previous installer, then a newer release exists
  player_keys v14; dead_api v14
  keys0=$(sha256sum "$T/v14/.config/DO27/key.map" | cut -d' ' -f1); user0=$(cat "$T/v14/.local/share/do27/profile/username")
  : > "$T/mirror/requests.log"
  launch v14
  check "old command: the game starts (no update possible)" 'waitfor "[ \$(plays v14) -ge 1 ]" 40'
  sleep 2
  check "old command: still the old build, no part requested" '[ "$(ver v14)" = v0.1.0 ] && [ "$(grep -c "^/assets/" $T/mirror/requests.log)" = 0 ]'
  check "old command: its release query got a 404" 'grep -q "^/deleted-repo/latest.json" $T/mirror/requests.log'
  echo "-- with a half-applied update left behind, the old command refuses to start the game (by design: two builds mixed), and can never finish it"
  old_leftovers v14
  launch v14
  sleep 6
  check "old command with update.mixed: the game is not started, and it says why" '[ "$(plays v14)" = 1 ] && grep -q "The update to v0.0.9 did not finish. Start Direct Order 27 again to continue it" $T/logs/v14.out'
  echo "-- the new install line over it"
  install_line v14 "$WT/install.sh"; rc=$?
  check "install line: exit 0" '[ "$rc" = 0 ]'
  check "install line: now v0.1.1" '[ "$(ver v14)" = v0.1.1 ]'
  check "install line: says it updates, with every changed part (5 of 6; c3 is the same in both)" 'grep -q "Updating to v0.1.1: 5 part(s) changed" $T/logs/v14.line'
  check "install line: exactly the 5 changed parts were requested" '[ "$(grep -c "^/assets/.*zst" $T/mirror/requests.log)" = 5 ]'
  check "install line: key.map kept byte for byte" '[ "$(sha256sum $T/v14/.config/DO27/key.map | cut -d" " -f1)" = "$keys0" ]'
  check "install line: alpha username kept" '[ "$(cat $T/v14/.local/share/do27/profile/username)" = "$user0" ]'
  check "install line: a file only the old build had is gone" '[ ! -e $T/v14/.local/share/do27-alpha/game/data/old-only.bin ]'
  check "install line: the half-applied-update marker is cleared" '[ ! -e $T/v14/.local/share/do27-alpha/update.mixed ]'
  check "install line: the download folder is cleared" '[ ! -e $T/v14/.local/share/do27-alpha/.download ]'
  check "install line: every part of the new build is there" '[ "$(ls $T/v14/.local/share/do27-alpha/chunks | wc -l)" = 6 ]'
  check "install line: the do27 command is re-pointed (new updater, release query on the new repository)" 'grep -q "wrapper 2" $T/v14/.local/bin/do27 && grep -qF "API=\"$M/latest.json\"" $T/v14/.local/bin/do27 && ! grep -q "deleted-repo" $T/v14/.local/bin/do27'
  check "install line: do27-uninstall and the app-menu entry are rewritten" 'grep -qF "do27-alpha" $T/v14/.local/bin/do27-uninstall && grep -qF "Exec=$T/v14/.local/bin/do27" $T/v14/.local/share/applications/do27-alpha.desktop'
  check "install line: the license is next to the game" '[ -s $T/v14/.local/share/do27-alpha/LICENSE-ALPHA.txt ]'
  check "install line: the preflight ran through the installed game" 'grep -q "args=preflight" $T/v14/game-started.marker'
  echo "-- the re-pointed command: starts the new build, updates nothing"
  : > "$T/mirror/requests.log"
  launch v14
  check "new command: the game starts" 'waitfor "[ \$(plays v14) -ge 2 ]" 40'
  sleep 2
  check "new command: no update, no part requested" '[ "$(ver v14)" = v0.1.1 ] && [ "$(grep -c "^/assets/" $T/mirror/requests.log)" = 0 ] && ! grep -q "updating to" $T/logs/v14.out'
  echo "-- the same case with the SAME build published again (nothing to re-download): the command is still re-pointed"
  new_home same; install_as same "$T/mirror/install.sh"; player_keys same; dead_api same     # the mirror is at v0.1.1: nothing newer
  install_line same "$WT/install.sh"; rc=$?
  check "same build: exit 0, v0.1.1, nothing downloaded" '[ "$rc" = 0 ] && [ "$(ver same)" = v0.1.1 ] && grep -q "You already have the latest build (v0.1.1, LOW package)" $T/logs/same.line'
  check "same build: key.map kept" 'grep -q "video.fov = 110" $T/same/.config/DO27/key.map'
  check "same build: the do27 command is re-pointed" 'grep -qF "API=\"$M/latest.json\"" $T/same/.local/bin/do27 && ! grep -q "deleted-repo" $T/same/.local/bin/do27'
fi

server_stop
check "the real HOME install was not touched" '[ "$(real_stamp)" = "$stamp0" ]'
echo; echo "RESULT: $pass passed, $fail failed"
[ "$fail" = 0 ]
