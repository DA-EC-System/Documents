// Sinh `ca-theo-so-do.md` và `ma-tran-quyen.md` từ bảng chuyển trạng thái của FE (`src/lib/machines`; D4 lấy từ
// `src/modules/finance/finance/domain` của backend) và bốn vai trò có sẵn (CEO, Admin, Sale, Kho) của backend
// (`src/modules/core/access/domain/catalog.ts`), để kế hoạch kiểm thử không lệch code. Backend cần `node_modules`.
// Chạy lại khi một trong hai thay đổi. Chạy trong thư mục FE (cần alias `@/` của Vite), Node 24:
//
//   node node_modules/.pnpm/vite-node@3.2.4*/node_modules/vite-node/vite-node.mjs \
//     ../Documents/kiem-thu/sinh-ca-kiem-thu.ts ../commerio-backend/src/modules/core/access/domain/catalog.ts \
//     ../Documents/kiem-thu
import { writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { listingMachine, shopMachine } from '@/lib/machines/channel';
import { orderMachine, packageMachine } from '@/lib/machines/order';
import { variantMachine } from '@/lib/machines/product';
import { goodsReceiptMachine, purchaseRequestMachine, supplierReturnMachine } from '@/lib/machines/purchasing';
import { returnMachine } from '@/lib/machines/returns';
import { adjustmentMachine, inspectionMachine } from '@/lib/machines/stockDocument';

const [catalogPath, outDir] = process.argv.slice(2);
const { BUILTIN_ROLES, PERMISSIONS } = await import(pathToFileURL(catalogPath).href);
// D4 chưa có bảng chuyển ở FE: lấy thẳng từ `domain/` của backend (cùng trường với FE).
const beModules = resolve(dirname(catalogPath), '../../..');
const beMachine = (file: string) => import(pathToFileURL(join(beModules, 'finance/finance/domain', file)).href);
const { settlementMachine } = await beMachine('settlement.ts');
const { configMachine } = await beMachine('config-version.ts');
// C1: bảng FE chưa có `resume_setup` của BE (`needs_reauth`, `disconnected` → `connecting`, 25 mục 6.1). Giữ bảng FE để không đổi mã ca
// đã dùng ở 27, nối thêm thao tác chỉ BE có vào cuối (nhãn tự đặt vì bảng BE không có nhãn).
const { shopMachine: beShopMachine } = await import(
  pathToFileURL(join(beModules, 'channel/channel/domain/shop.ts')).href
);
const BE_ONLY_LABEL: Record<string, string> = { resume_setup: 'Tiếp tục thiết lập' };
const feShopActions = new Set(shopMachine.transitions.map((t) => t.action as string));
const shopWithBe = {
  transitions: [
    ...(shopMachine.transitions as readonly Transition[]),
    ...(beShopMachine.transitions as Transition[])
      .filter((t) => !feShopActions.has(t.action))
      .map((t) => ({ ...t, label: BE_ONLY_LABEL[t.action] ?? t.action })),
  ],
};

const ROLES = ['ceo', 'admin', 'sale', 'kho'] as const;
const ROLE_NAME: Record<string, string> = { ceo: 'CEO', admin: 'Admin', sale: 'Sale', kho: 'Kho' };
const hasPerm = (role: string, perm: string) => (BUILTIN_ROLES[role].permissions as string[]).includes(perm);
const rolesWith = (perm?: string) => (perm ? ROLES.filter((r) => hasPerm(r, perm)) : [...ROLES]);
const names = (roles: readonly string[]) => roles.map((r) => ROLE_NAME[r]).join(', ');
const code = (s: string) => `\`${s}\``;

interface Transition {
  from: string | readonly string[];
  to: string;
  action: string;
  label: string;
  permission?: string;
  needsSecondPerson?: boolean;
  needsReason?: boolean;
  system?: boolean;
  guard?: (record: never) => string | null;
}

const MACHINES: { id: string; name: string; diagram: string; machine: { transitions: readonly Transition[] } }[] = [
  { id: 'A1', name: 'Đề nghị nhập', diagram: 'de-nghi-nhap.html', machine: purchaseRequestMachine },
  { id: 'A2', name: 'Phiếu nhận hàng', diagram: 'phieu-nhan.html', machine: goodsReceiptMachine },
  { id: 'B1', name: 'Trạng thái kinh doanh sản phẩm', diagram: 'san-pham.html', machine: variantMachine },
  { id: 'B3a', name: 'Phiếu kho (kiểm kê, xuất huỷ, chuyển chờ xử lý)', diagram: 'phieu-kho.html', machine: adjustmentMachine },
  { id: 'B3b', name: 'Phiếu kiểm hàng về', diagram: 'phieu-kho.html', machine: inspectionMachine },
  { id: 'B4', name: 'Phiếu trả NCC', diagram: 'phieu-tra-ncc.html', machine: supplierReturnMachine },
  { id: 'C1', name: 'Gian hàng', diagram: 'gian-hang.html', machine: shopWithBe },
  { id: 'C2', name: 'Listing', diagram: 'listing.html', machine: listingMachine },
  { id: 'D1', name: 'Đơn bán', diagram: 'don-ban-full.html', machine: orderMachine },
  { id: 'D2', name: 'Kiện hàng', diagram: 'kien-full.html', machine: packageMachine },
  { id: 'D3', name: 'Yêu cầu trả hàng', diagram: 'yeu-cau-tra.html', machine: returnMachine },
  { id: 'D42', name: 'Trạng thái thanh toán của đơn (BE)', diagram: 'thanh-toan.html', machine: settlementMachine },
  { id: 'D44', name: 'Phiên bản cấu hình phí, thuế, ngưỡng lệch (BE)', diagram: 'phien-ban-cau-hinh.html', machine: configMachine },
];

const fromList = (t: Transition) => (typeof t.from === 'string' ? [t.from] : [...t.from]);
/** Mã lỗi guard trả về, đọc từ thân hàm (guard chỉ trả chuỗi hằng; Vite đổi nháy đơn thành nháy kép). */
const guardCodes = (t: Transition) =>
  t.guard ? [...new Set(String(t.guard).match(/['"]([a-z][a-z0-9_]+)['"]/g) ?? [])].map((s) => s.slice(1, -1)) : [];

const sections: string[] = [];
const summary: string[] = [];
let totalOk = 0;
let totalBlocked = 0;

for (const { id, name, diagram, machine } of MACHINES) {
  const ts = machine.transitions;
  const states = [...new Set(ts.flatMap((t) => [...fromList(t), t.to]))];
  const actions = [...new Set(ts.map((t) => t.action))];
  const ok: string[] = [];
  const blocked: string[] = [];

  for (const t of ts) {
    const who = t.system ? 'Hệ thống / sàn' : names(rolesWith(t.permission)) || '— (chưa vai trò có sẵn nào có quyền)';
    const g = guardCodes(t);
    const rules = [
      t.permission && `quyền ${code(t.permission)}`,
      t.needsSecondPerson && 'khác người lập',
      t.needsReason && 'bắt buộc lý do',
      g.length && `điều kiện: ${g.map(code).join(', ')}`,
    ].filter(Boolean);
    for (const from of fromList(t)) {
      const caseId = `${id}-${String(ok.length + 1).padStart(2, '0')}`;
      ok.push(`| ${caseId} | ${code(from)} | ${t.label} (${code(t.action)}) | ${code(t.to)} | ${who} | ${rules.join('; ') || '—'} |`);
      if (t.system) {
        blocked.push(`| ${caseId}x | ${code(from)} | Người dùng gọi ${code(t.action)} (bước của hệ thống) | 409 ${code('invalid_transition')} |`);
        continue;
      }
      const lacking = ROLES.filter((r) => !rolesWith(t.permission).includes(r));
      if (t.permission && lacking.length)
        blocked.push(`| ${caseId}q | ${code(from)} | ${names(lacking)} gọi ${code(t.action)} | 403 ${code('forbidden')} |`);
      if (t.needsSecondPerson)
        blocked.push(`| ${caseId}p | ${code(from)} | Người lập tự làm "${t.label}" | 409 ${code('second_person_required')} |`);
      if (t.needsReason) blocked.push(`| ${caseId}r | ${code(from)} | ${t.label} không ghi lý do | 422 ${code('reason_required')} |`);
      for (const gc of g) blocked.push(`| ${caseId}g | ${code(from)} | ${t.label} khi vi phạm điều kiện | 409 ${code(gc)} |`);
    }
  }

  // Chuyển ngoài bảng: ở mỗi trạng thái, mọi thao tác của chứng từ không có mũi tên đi ra từ trạng thái đó.
  let x = 0;
  for (const s of states) {
    const allowed = new Set(ts.filter((t) => fromList(t).includes(s)).map((t) => t.action));
    const off = actions.filter((a) => !allowed.has(a));
    if (!off.length) continue;
    const final = allowed.size === 0 ? ' (cuối)' : '';
    blocked.push(
      `| ${id}-X${String(++x).padStart(2, '0')} | ${code(s)}${final} | Gọi ${off.map(code).join(', ')} | 409 ${code('invalid_transition')}, trạng thái không đổi |`,
    );
  }

  totalOk += ok.length;
  totalBlocked += blocked.length;
  summary.push(`| [${id}](#${id.toLowerCase()}) | ${name} | ${states.length} | ${ts.length} | ${ok.length} | ${blocked.length} |`);
  sections.push(
    `## ${id}`,
    '',
    `**${name}.** Sơ đồ \`so-do-vong-doi/${diagram}\`: ${states.length} trạng thái, ${ts.length} mũi tên.`,
    '',
    '**Ca đúng**',
    '',
    '| Mã ca | Từ | Thao tác | Đến | Ai làm | Kiểm kèm |',
    '|---|---|---|---|---|---|',
    ...ok,
    '',
    '**Ca bị chặn**',
    '',
    '| Mã ca | Ở trạng thái | Làm gì | Kết quả đúng |',
    '|---|---|---|---|',
    ...blocked,
    '',
  );
}

writeFileSync(
  join(outDir, 'ca-theo-so-do.md'),
  [
    '# Ca kiểm thử theo sơ đồ trạng thái',
    '',
    '> File sinh tự động bằng `sinh-ca-kiem-thu.ts` từ bảng chuyển của FE (`src/lib/machines`) và vai trò có sẵn của backend. Không sửa tay; sửa bảng chuyển rồi chạy lại. Cách dùng ở `26-ke-hoach-kiem-thu.md` §3.',
    '',
    '| Sơ đồ | Chứng từ | Trạng thái | Mũi tên | Ca đúng | Ca bị chặn |',
    '|---|---|---|---|---|---|',
    ...summary,
    `| | **Tổng** | | | **${totalOk}** | **${totalBlocked}** |`,
    '',
    'Hậu tố mã ca bị chặn: `q` thiếu quyền, `p` người lập tự làm bước cần người thứ hai, `r` thiếu lý do, `g` vi phạm điều kiện dữ liệu, `x` người dùng gọi bước của hệ thống, `X` thao tác không có mũi tên từ trạng thái đó.',
    '',
    'D4.1 (sổ tiền) và D4.3 (đối soát) không có máy trạng thái nên không có mục ở đây. Ca API của chúng đặt mã `D41-nn`, `D43-nn` thẳng trong test BE (`test/blackbox/d4-tien.test.ts`); ca API không gắn mũi tên của D4.2, D4.4 dùng hậu tố chữ (`D42-L`, `D44-V`, `D44-Q`).',
    '',
    ...sections,
  ].join('\n'),
);

const groups = new Map<string, { code: string; description: string }[]>();
for (const p of PERMISSIONS as { code: string; description: string }[]) {
  const mod = p.code.split('.')[0];
  groups.set(mod, [...(groups.get(mod) ?? []), p]);
}
writeFileSync(
  join(outDir, 'ma-tran-quyen.md'),
  [
    '# Ma trận vai trò × quyền',
    '',
    '> File sinh tự động bằng `sinh-ca-kiem-thu.ts` từ `BUILTIN_ROLES` của backend. Không sửa tay. Cách kiểm ở `26-ke-hoach-kiem-thu.md` §4.',
    '',
    `${PERMISSIONS.length} quyền, 4 vai trò có sẵn. Ô trống: gọi API cần quyền đó phải nhận 403 \`forbidden\`, nút tương ứng không hiện.`,
    '',
    `| Phân hệ | Quyền | Việc | ${ROLES.map((r) => ROLE_NAME[r]).join(' | ')} |`,
    `|---|---|---|${ROLES.map(() => ':-:').join('|')}|`,
    ...[...groups].flatMap(([mod, perms]) =>
      perms.map((p, i) => `| ${i ? '' : mod} | ${code(p.code)} | ${p.description} | ${ROLES.map((r) => (hasPerm(r, p.code) ? '✓' : '')).join(' | ')} |`),
    ),
    `| | | **Số quyền** | ${ROLES.map((r) => `**${BUILTIN_ROLES[r].permissions.length}**`).join(' | ')} |`,
    '',
  ].join('\n'),
);

console.log(`ca đúng ${totalOk}, ca bị chặn ${totalBlocked}, quyền ${PERMISSIONS.length}`);
