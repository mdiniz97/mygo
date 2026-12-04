# usage: bash ci-debug/run.sh <mode>
set +e
mkdir -p artifacts
if [ "$1" = suite ]; then bun install --frozen-lockfile >/dev/null && bun run build >/dev/null; fi
pwsh -File ci-debug/minimize.ps1
cd internal/e2e && go test -c -o e2e.test.exe . || exit 1
export MYGO_E2E=1
case "$1" in
  toggle) ./e2e.test.exe -test.run '^TestFlyoutToggle$' -test.count=30 -test.v -test.timeout=20m 2>&1 | tee ../../artifacts/toggle.log ;;
  flyouts) ./e2e.test.exe -test.run 'Flyout' -test.count=8 -test.v -test.timeout=20m 2>&1 | tee ../../artifacts/flyouts.log ;;
  full) ./e2e.test.exe -test.v -test.timeout=12m 2>&1 | tee ../../artifacts/full1.log
        ./e2e.test.exe -test.run 'Flyout' -test.count=3 -test.v -test.timeout=8m 2>&1 | tee ../../artifacts/full2.log ;;
  suite) ./e2e.test.exe -test.count=${2:-5} -test.v -test.timeout=26m 2>&1 | tee ../../artifacts/suite.log ;;
esac
cd ../..
grep -h -- '--- FAIL\|did not reach' artifacts/*.log | head -50
echo "toggle passes: $(grep -h -c -- '--- PASS: TestFlyoutToggle' artifacts/*.log) fails: $(grep -h -c -- '--- FAIL: TestFlyoutToggle' artifacts/*.log)"
