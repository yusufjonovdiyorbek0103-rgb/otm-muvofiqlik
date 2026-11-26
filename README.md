# OTM me'yoriy muvofiqlik platformasi

Oliy ta'lim tashkilotining kontingenti, bino maydoni, o'quv xonalari, kadrlar va infratuzilma ma'lumotlarini
VMQ-80 (litsenziyalash nizomi, oliy ta'lim pasporti) va Vazirlikning 3335-son buyrug'i me'yorlari bilan solishtiradi.

- Sayt: GitHub Pages (`index.html`, build kerak emas)
- Ma'lumotlar: Supabase (`supabase/001_otm_assessments.sql`)
  - jadvalga to'g'ridan-to'g'ri kirish yopiq; faqat `otm_list`, `otm_get`, `otm_create`, `otm_update`, `otm_delete` funksiyalari
  - har bir baholash uchun maxfiy tahrirlash kaliti yaratiladi (bazada faqat sha256 xeshi saqlanadi)
- Havolalar: `?id=<uuid>` — faqat ko'rish; `?id=<uuid>&key=<kalit>` — tahrirlash
