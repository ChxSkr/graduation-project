/**
 * 消费记录页数据链路复现验证（对照 CardApi.listRecords 归一化 + RecordPage.getGroupedRecords 分组）
 * 输入：同目录 raw_records.json（真实后端 /card/records 响应）、raw_summary.json
 */
const fs = require('fs');
const path = require('path');

const rawResp = JSON.parse(fs.readFileSync(path.join(__dirname, 'raw_records.json'), 'utf8'));
const sumResp = JSON.parse(fs.readFileSync(path.join(__dirname, 'raw_summary.json'), 'utf8'));
const rawList = rawResp.data || [];
const summaries = sumResp.data || [];

// ---- 复刻 CardApi 私有方法 ----
const toRecordType = (raw) => (raw === 'recharge' ? 'recharge' : 'consume');
const toDisplayTime = (raw) => {
  if (!raw) return '';
  const n = raw.includes('T') ? raw.replace('T', ' ') : raw;
  return n.length >= 16 ? n.substring(0, 16) : n;
};
const toConsumptionRecord = (raw) => ({
  id: String(raw.id),
  amount: Number(raw.amount),
  type: toRecordType(raw.type),
  location: raw.location ? raw.location : '',
  time: toDisplayTime(raw.recordTime ? raw.recordTime : ''),
  description: raw.description ? raw.description : ''
});

const UNKNOWN_MONTH = '未知月份';

// ---- 修复前：旧逻辑（直读 record.time 并 continue 丢弃）----
const oldGroup = (records) => {
  const map = new Map();
  for (const r of records) {
    if (!r.time || r.time.length < 7) continue; // 旧逻辑
    const m = r.time.substring(0, 7);
    if (!map.has(m)) map.set(m, []);
    map.get(m).push(r);
  }
  return [...map.entries()].map(([month, recs]) => ({ month, count: recs.length }));
};

// ---- 修复后 ----
const newGroup = (records) => {
  const map = new Map();
  for (const r of records) {
    const m = r.time && r.time.length >= 7 ? r.time.substring(0, 7) : UNKNOWN_MONTH;
    if (!map.has(m)) map.set(m, []);
    map.get(m).push(r);
  }
  const groups = [...map.entries()].map(([month, recs]) => ({ month, count: recs.length, recs }));
  groups.sort((a, b) => {
    if (a.month === UNKNOWN_MONTH) return 1;
    if (b.month === UNKNOWN_MONTH) return -1;
    return b.month.localeCompare(a.month);
  });
  return groups;
};

let pass = 0, fail = 0;
const assert = (label, cond, extra) => {
  if (cond) { pass++; console.log(`  PASS  ${label}`); }
  else { fail++; console.log(`  FAIL  ${label}${extra ? ' | ' + extra : ''}`); }
};

console.log(`后端返回记录数：${rawList.length}，月度汇总条数：${summaries.length}\n`);

console.log('[1] 修复前（旧逻辑：直读 record.time）');
const before = oldGroup(rawList);
console.log('    分组结果：', JSON.stringify(before));
assert('旧逻辑把全部记录丢弃（复现用户症状）', before.length === 0 && rawList.length > 0,
  `实际分组数=${before.length}`);

console.log('\n[2] 修复后（CardApi 归一化 + 分组兜底）');
const normalized = rawList.map(toConsumptionRecord);
console.log('    归一化首条：', JSON.stringify(normalized[0]));
const after = newGroup(normalized);
console.log('    分组结果：', JSON.stringify(after.map(g => ({ month: g.month, count: g.count }))));
const total = after.reduce((s, g) => s + g.count, 0);
assert('记录零丢失：分组总数 == 后端返回数', total === rawList.length, `分组总数=${total} 期望=${rawList.length}`);
assert('time 字段全部非空', normalized.every(r => r.time.length >= 16),
  '有空值: ' + JSON.stringify(normalized.filter(r => r.time.length < 16).map(r => r.id)));
assert('time 不含 ISO 的 T 分隔符', normalized.every(r => !r.time.includes('T')));
assert('id 已归一化为字符串', normalized.every(r => typeof r.id === 'string'));
assert('type 收敛为 recharge/consume', normalized.every(r => r.type === 'recharge' || r.type === 'consume'));
assert('按月份降序分组', after.length > 0 && after.every((g, i) => i === 0 || after[i - 1].month.localeCompare(g.month) > 0),
  JSON.stringify(after.map(g => g.month)));
assert('未知月份分组不存在（正常数据）', !after.some(g => g.month === UNKNOWN_MONTH));
assert('金额符号符合后端约定（充值正/消费负）',
  normalized.every(r => (r.type === 'recharge') === (r.amount > 0)));

console.log('\n[3] 筛选 tab 复现（RecordPage.getFilteredRecords）');
for (const t of ['all', 'recharge', 'consume']) {
  const f = t === 'all' ? normalized : normalized.filter(r => r.type === t);
  const g = newGroup(f);
  const n = g.reduce((s, x) => s + x.count, 0);
  console.log(`    ${t.padEnd(9)} → ${n} 条，分组 ${JSON.stringify(g.map(x => x.month))}`);
  assert(`筛选 ${t} 不丢记录`, n === f.length);
}

console.log('\n[4] 概览区月份前缀（getSummaryMonthPrefix）');
const sorted = summaries.slice().sort((a, b) => b.month.localeCompare(a.month));
const prefix = sorted.length ? sorted[0].month + ' ' : '本月';
console.log(`    前缀="${prefix}" 充值=${sorted[0] ? sorted[0].totalRecharge : 0} 消费=${sorted[0] ? sorted[0].totalConsume : 0}`);
const latestGroup = after.length ? after[0].month : null;
assert('概览月份与列表首组月份一致', latestGroup === sorted[0].month, `列表=${latestGroup} 概览=${sorted[0].month}`);

console.log('\n[5] RechargePage「最近充值记录」复现（listRecords("recharge").slice(0,3)）');
const recharges = normalized.filter(r => r.type === 'recharge');
console.log(`    充值记录 ${recharges.length} 条，取前 3：`, recharges.slice(0, 3).map(r => `${r.time} ${r.location} +${r.amount}`));
assert('充值记录 time 可展示', recharges.slice(0, 3).every(r => /^\d{4}-\d{2}-\d{2} \d{2}:\d{2}$/.test(r.time)));

console.log(`\n===== PASS ${pass} / FAIL ${fail} =====`);
process.exit(fail === 0 ? 0 : 1);
