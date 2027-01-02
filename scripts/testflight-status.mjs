// Query only the selected build. Neither Apple responses nor credentials belong in public logs.
import { sign } from 'node:crypto';
import { appendFileSync, readFileSync } from 'node:fs';

const { BUILD, ASC_KEY_ID, ASC_ISSUER_ID, ASC_KEY_P8, GITHUB_STEP_SUMMARY } = process.env;
const encode = value => Buffer.from(JSON.stringify(value)).toString('base64url');

async function readApple(path, filters) {
  const request = new URL('https://api.appstoreconnect.apple.com/v1/' + path);
  request.search = new URLSearchParams(filters);
  const now = Math.floor(Date.now() / 1000);
  const header = encode({ alg: 'ES256', typ: 'JWT', kid: ASC_KEY_ID });
  const claims = encode({
    aud: 'appstoreconnect-v1', iss: ASC_ISSUER_ID, iat: now, exp: now + 120,
    scope: [`GET ${request.pathname}${decodeURIComponent(request.search)}`],
  });
  const unsigned = `${header}.${claims}`;
  const signature = sign('sha256', Buffer.from(unsigned), { key: ASC_KEY_P8, dsaEncoding: 'ieee-p1363' });
  const response = await fetch(request, {
    method: 'GET', redirect: 'error', signal: AbortSignal.timeout(30000),
    headers: { Authorization: `Bearer ${unsigned}.${signature.toString('base64url')}` },
  });
  if (!response.ok) {
    console.error(`App Store Connect (${path}) HTTP ${response.status}`);
    throw new Error();
  }
  return response.json();
}

async function status() {
  if (!/^[1-9]\d*(?:\.\d+)?$/.test(BUILD) || !ASC_KEY_ID || !ASC_ISSUER_ID || !ASC_KEY_P8) throw new Error();
  const project = readFileSync('Irohakari.xcodeproj/project.pbxproj', 'utf8');
  const versions = new Set([...project.matchAll(/MARKETING_VERSION = ([\d.]+);/g)].map(match => match[1]));
  if (versions.size !== 1) throw new Error();
  const [version] = versions;
  const apps = await readApple('apps', { 'filter[bundleId]': 'com.irohakari.app', 'fields[apps]': 'bundleId' });
  if (apps.data.length !== 1) throw new Error();
  const { data, included = [] } = await readApple('builds', {
    'filter[app]': apps.data[0].id, 'filter[version]': BUILD, 'filter[preReleaseVersion.version]': version,
    include: 'buildBetaDetail,betaGroups', 'fields[builds]': 'expired,processingState,buildBetaDetail,betaGroups',
    'fields[betaGroups]': 'isInternalGroup', 'fields[buildBetaDetails]': 'internalBuildState',
  });
  if (data.length === 0) return 'このビルドはまだ見つかりません。';
  if (data.length !== 1) throw new Error();
  const { processingState, expired } = data[0].attributes;
  const beta = included.find(entry => entry.type === 'buildBetaDetails');
  const assigned = included.some(entry => entry.type === 'betaGroups' && entry.attributes.isInternalGroup);
  const state = value => /^[A-Z_]{1,64}$/.test(value) ? value : '不明';
  return [
    `いろはかり ${version} (${BUILD})`,
    `- 処理状況　${state(processingState)}`,
    `- 内部テスト　${expired ? 'EXPIRED' : state(beta?.attributes.internalBuildState)}`,
    `- 内部グループへの割り当て　${assigned ? 'あり' : '未確認'}`,
  ].join('\n');
}

try {
  const summary = await status();
  console.log(summary);
  if (GITHUB_STEP_SUMMARY) appendFileSync(GITHUB_STEP_SUMMARY, summary + '\n');
} catch {
  console.error('ビルド番号、プロジェクトのバージョン、APIキーと権限を確認してください。');
  process.exitCode = 1;
}
