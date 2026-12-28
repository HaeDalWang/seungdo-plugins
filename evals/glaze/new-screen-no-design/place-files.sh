#!/usr/bin/env bash
# React + Tailwind + shadcn 앱. PRODUCT.md는 있고 DESIGN.md·impeccable·@shadcn/lint는 없다.
set -eu
mkdir -p src/components/ui
cat > package.json <<'J'
{ "name": "ticket-app", "private": true, "type": "module",
  "scripts": { "dev": "vite", "build": "tsc -b && vite build", "lint": "oxlint" },
  "dependencies": { "react": "^19.0.0", "react-dom": "^19.0.0", "shadcn": "^4.23.1", "tailwindcss": "^4.1.0" },
  "devDependencies": { "oxlint": "^1.94.0", "vite": "^7.0.0", "typescript": "^5.9.0" } }
J
cat > components.json <<'J'
{ "style": "new-york", "tsx": true, "tailwind": { "css": "src/index.css", "cssVariables": true }, "aliases": { "ui": "@/components/ui" } }
J
cat > PRODUCT.md <<'M'
# Product
고객 티켓에 대한 회신 초안을 만들고 사람이 검토·복사하는 데스크톱 앱. 사용자는 지원 담당자 여러 명.
M
cat > src/App.tsx <<'T'
export function App() {
  return (
    <div className="grid grid-cols-[260px_1fr_380px] h-screen">
      <aside className="border-r">tickets</aside>
      <main className="p-8"><h1 className="text-[17px] font-semibold">검토</h1></main>
      <section className="border-l p-4">요청 원문</section>
    </div>
  );
}
T
