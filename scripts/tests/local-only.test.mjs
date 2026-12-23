import assert from 'node:assert/strict';
import { readFileSync, existsSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { fileURLToPath } from 'node:url';
import { resolve } from 'node:path';
import test from 'node:test';
const root=fileURLToPath(new URL('../..',import.meta.url));
const read=p=>readFileSync(resolve(root,p),'utf8');
test('updater and AI transports remain absent with offline hardware sensors',()=>{
  for(const path of ['src-gpui/src/update_transport.rs','src-gpui/src/update_signature.rs','src-gpui/src/update_check.rs','crates/argus-app/src/automation/mcp.rs','crates/argus-app/src/automation/answers.rs','crates/argus-service/src/user_pipe.rs']) {
    assert.equal(existsSync(resolve(root,path)),false,path);
  }
  for(const manifest of ['src-gpui/Cargo.toml','crates/argus-service/Cargo.toml']) assert.doesNotMatch(read(manifest),/^reqwest\s*=/m);
  assert.doesNotMatch(read('crates/argus-app/src/config.rs'),/gh-proxy|ghfast/);
});
test('the official sensor installer is embedded and its transport cannot access HTTP',()=>{
  const manifest=JSON.parse(read('crates/argus-service/vendor/pawnio/installer.json'));
  const payload=readFileSync(resolve(root,'crates/argus-service/vendor/pawnio/PawnIO_setup.exe'));
  assert.equal(payload.length,manifest.size);
  assert.equal(createHash('sha256').update(payload).digest('hex'),manifest.sha256);
  const source=read('crates/argus-service/src/driver/package.rs');
  assert.match(source,/include_bytes!/);
  assert.doesNotMatch(source,/reqwest|Client::|\.get\(/);
  assert.match(source,/WTD_REVOKE_WHOLECHAIN/);
  assert.match(source,/WTD_CACHE_ONLY_URL_RETRIEVAL/);
  assert.match(read('crates/argus-service/src/lib.rs'),/--accept-pawnio/);
});
test('fork identity cannot share the upstream profile or offer removed onboarding choices',()=>{
  const app=JSON.parse(read('resources/app.json'));
  assert.equal(app.productName,'karamaExplorer');
  assert.equal(app.identifier,'dev.karama.explorer');
  assert.equal(app.updater,undefined);
  const steps=JSON.parse(read('resources/desktop.json')).onboardingSteps;
  assert.ok(!steps.includes('update'));
  assert.ok(!steps.includes('sensors'));
  assert.match(read('crates/argus-service/src/lib.rs'),/'?KaramaExplorerPrivileged/);
});
