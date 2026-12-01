#!/bin/bash
# يسحب الشعب من بانر، وإن تغيرت (أو مر وقت على آخر فحص) يرفع sections.json إلى GitHub
# يبدأ دائماً من نسخة GitHub نفسها، فلا يعلق أبداً في دمج أو تعارض مع الحاسوب أو الجوال
cd "$(dirname "$0")" || exit 1
echo "== $(date '+%F %T')"
sync_repo() {
  git rebase --abort 2>/dev/null; git merge --abort 2>/dev/null
  git fetch -q origin && git checkout -qf main && git reset -q --hard origin/main
}
for try in 1 2; do
  sync_repo || { echo "تعذر الاتصال بـ GitHub"; exit 1; }
  python3 build_sections.py --fetch --only-if-changed -o sections.json || exit 1
  if git diff --quiet sections.json; then echo "لا حاجة للرفع"; exit 0; fi
  git add sections.json && git commit -qm "تحديث الشعب $(date +%F)"
  if git push -q; then echo "تم الرفع"; exit 0; fi
  # نشر جهاز آخر في نفس اللحظة: نعيد من نسخته (غالباً لن يلزم رفع لأنه فحص للتو)
  echo "رُفض الرفع، أعيد المحاولة من النسخة الأحدث…"
  sleep 10
done
sync_repo
echo "لم أرفع هذه المرة؛ سأحاول في التشغيل القادم"
