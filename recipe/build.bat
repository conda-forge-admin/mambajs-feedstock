@echo on
setlocal enabledelayedexpansion

call yarn install --frozen-lockfile || exit /b 1
call yarn workspace @emscripten-forge/mambajs-core run build || exit /b 1
call yarn workspace @emscripten-forge/mambajs run build || exit /b 1
call yarn workspace @emscripten-forge/mambajs-cli run build || exit /b 1

rem Run the hoisted esbuild directly: on Windows, npx resolved the
rem node_modules\.bin shim to a wrong path (missing work\node_modules).
node node_modules\esbuild\bin\esbuild packages/mambajs-cli/dist/index.js ^
  --bundle ^
  --platform=node ^
  --outfile=mambajs.js || exit /b 1

md %PREFIX%\Library\lib\mambajs
copy mambajs.js %PREFIX%\Library\lib\mambajs\mambajs.js || exit /b 1

md %PREFIX%\Library\bin
copy %RECIPE_DIR%\mambajs.cmd %PREFIX%\Library\bin\mambajs.cmd || exit /b 1
