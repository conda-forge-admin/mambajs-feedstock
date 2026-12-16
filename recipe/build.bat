@echo on
setlocal enabledelayedexpansion

call yarn install --immutable || exit /b 1
rem See build.sh for why lerna is bypassed.
call yarn workspaces foreach --all --topological run build || exit /b 1

rem The CLI build already emits a self-contained node bundle.
md %PREFIX%\Library\lib\mambajs
copy packages\mambajs-cli\dist\index.js %PREFIX%\Library\lib\mambajs\mambajs.js || exit /b 1

md %PREFIX%\Library\bin
copy %RECIPE_DIR%\mambajs.cmd %PREFIX%\Library\bin\mambajs.cmd || exit /b 1
