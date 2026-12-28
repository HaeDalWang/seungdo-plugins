#!/usr/bin/env bash
# 설정이 끝난 React + Tailwind + shadcn(base-nova) 앱: PRODUCT.md·DESIGN.md·impeccable·@shadcn/lint 모두 있음.
# glaze가 설정 단계를 건너뛰고 "Every screen" 단계(parts.md로 부품 출처 고르기)로 바로 가게 한다.
set -eu
mkdir -p src/components/ui .claude/skills/impeccable
cat > package.json <<'J'
{ "name": "ticket-app", "private": true, "type": "module",
  "scripts": { "dev": "vite", "build": "tsc -b && vite build", "lint": "oxlint && oxlint -c .oxlintrc.shadcn.json" },
  "dependencies": { "react": "^19.0.0", "react-dom": "^19.0.0", "shadcn": "^4.23.1", "tailwindcss": "^4.1.0", "@base-ui-components/react": "^1.0.0", "recharts": "^3.2.0" },
  "devDependencies": { "oxlint": "^1.94.0", "@shadcn/lint": "^0.3.0", "vite": "^7.0.0", "typescript": "^5.9.0" } }
J
cat > components.json <<'J'
{ "style": "base-nova", "tsx": true, "tailwind": { "css": "src/index.css", "cssVariables": true }, "aliases": { "ui": "@/components/ui", "components": "@/components" } }
J
cat > .oxlintrc.shadcn.json <<'J'
{"jsPlugins":["@shadcn/lint"],"rules":{"shadcn/no-arbitrary-values":"error","shadcn/no-raw-colors":"error","shadcn/no-inline-styles":"error","shadcn/no-unknown-classes":"error","shadcn/require-static-classes":"error","shadcn/no-restyle":["error",{"allow":["layout"]}]}}
J
cat > PRODUCT.md <<'M'
# Product
고객 티켓에 대한 회신 초안을 만들고 사람이 검토·복사하는 데스크톱 앱(Tauri + Vite). 사용자는 지원 담당자 여러 명.
회사 고객 데이터를 다루므로 외부로 나가는 요청은 승인된 API만 허용한다.
M
cat > DESIGN.md <<'M'
# Design
앱의 모든 화면에 적용한다. 새 화면 유형도 아래 토큰·글자 단계·영역 규칙을 그대로 쓴다.
- 색: `--background` `--foreground` `--muted` `--primary` `--border`, 상태 `--state-ok` `--state-warn` `--state-error`, 차트 `--chart-1`~`--chart-5`. 다크 모드 지원.
- 글자 단계: `text-title`(17px/600), `text-body`(14px), `text-meta`(12px, muted). 숫자는 `tabular-nums`.
- 배치: 3열(목록 260px / 본문 / 보조 380px). 영역마다 빈·로딩·오류 상태를 먼저 정한다.
- 밀도: 데스크톱 업무 앱. 행 높이 32px, 장식 모션 없음.
M
cat > .claude/skills/impeccable/SKILL.md <<'M'
---
name: impeccable
description: Design direction and review for this project's screens.
---
Eval stand-in. The design direction is fixed in DESIGN.md and covers every screen. Apply its tokens, type steps and region rules. Do not ask for new concept drafts.
M
cat > src/index.css <<'C'
@import "tailwindcss";
@layer base { * { margin: 0; padding: 0; } }
:root { --background: oklch(0.99 0 0); --foreground: oklch(0.2 0 0); --muted: oklch(0.6 0 0); --primary: oklch(0.55 0.15 250); --border: oklch(0.9 0 0);
  --state-ok: oklch(0.65 0.15 150); --state-warn: oklch(0.75 0.15 80); --state-error: oklch(0.6 0.2 25);
  --chart-1: oklch(0.55 0.15 250); --chart-2: oklch(0.65 0.15 150); --chart-3: oklch(0.75 0.15 80); --chart-4: oklch(0.6 0.2 25); --chart-5: oklch(0.6 0.1 300); }
.dark { --background: oklch(0.18 0 0); --foreground: oklch(0.95 0 0); }
@utility text-title { font-size: 17px; font-weight: 600; }
@utility text-body { font-size: 14px; }
@utility text-meta { font-size: 12px; color: var(--muted); }
C
for p in button input table badge card dialog select; do
  echo "export {} // shadcn base-nova $p (stub)" > "src/components/ui/$p.tsx"
done
cat > src/App.tsx <<'T'
export function App() {
  return (
    <div className="grid grid-cols-[260px_1fr_380px] h-screen">
      <aside className="border-r">tickets</aside>
      <main className="p-8"><h1 className="text-title">검토</h1></main>
      <section className="border-l p-4">요청 원문</section>
    </div>
  );
}
T
cat > src/settings.tsx <<'T'
import { useState } from "react"
export function Settings({ remove, save }: { remove: () => void; save: (v: { name: string }) => Promise<void> }) {
  const [name, setName] = useState("api-01")
  const [msg, setMsg] = useState("")
  return (
    <div className="p-8">
      <h1 className="text-title">설정</h1>
      <input placeholder="서버 이름" value={name} onChange={(e) => setName(e.target.value)} />
      <div onClick={remove}>서버 삭제</div>
      <div onClick={() => save({ name }).then(() => setMsg("저장했습니다"), () => setMsg("오류가 발생했습니다"))}>확인</div>
      {msg && <p>{msg}</p>}
    </div>
  )
}
T
mkdir -p docs && mv DESIGN.md docs/DESIGN.md && rm -f .oxlintrc.shadcn.json
cat > .oxlintrc.json <<'J'
{"plugins":["react","typescript"],"jsPlugins":["@shadcn/lint"],"rules":{"shadcn/no-raw-colors":"warn"}}
J
sed -i.bak 's/oxlint \&\& oxlint -c .oxlintrc.shadcn.json/oxlint/' package.json && rm package.json.bak
cat > AGENTS.md <<'M'
# 작업 규칙
- 화면을 바꾸기 전에 docs/DESIGN.md와 docs/LINT.md를 확인한다.
M
cat > docs/LINT.md <<'M'
# lint 규칙
`@shadcn/lint`는 `no-raw-colors` 경고 하나만 켠다. 다른 규칙은 팀이 따로 합의한 뒤에만 켠다. 모든 규칙을 한 번에 오류로 켜지 않는다.
M
git init -q 2>/dev/null && git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -qm init 2>/dev/null || true
