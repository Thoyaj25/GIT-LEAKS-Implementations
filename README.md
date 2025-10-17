Steps: 
DEV
git clone https://github.com/accorian-gorico/gorico_admin_console_api.git
cd gorico_admin_console_api.git/
git checkout dev
git pull origin dev
git checkout -b feat/dev/oct2025/GD-63-gitleaks-implementation
add  .husky/pre-commit,   .gitleaks.toml 
npm install husky --save-dev 
npx husky install               (if any error or warning throws, try this command) 
npm i --legacy-peer-deps
git status
git add .
git commit -m "gitleaks implementation"
git push 
git push --set-upstream origin feat/dev/oct2025/GD-63-gitleaks-implementation
raise a PR
QA:
git checkout qa
git pull origin qa
git checkout -b "feat/qa/oct2025/GD-63-gitleaks-implementation"
add  .husky/pre-commit,   .gitleaks.toml 
verify all the files are existed or not
npm -v, gitleaks --version
git add .
git commit -m "gitleaks implementation"
git push 
git push --set-upstream origin feat/qa/oct2025/GD-63-gitleaks-implementation
raise a PR
-------------------------------------------------------------------------------
