# Fast Food CRM (POS)

Fast food kafelar uchun desktop POS/CRM ilovasi. Flutter bilan yozilgan, lokal SQLite bazada ishlaydi va kassirlar uchun touch-friendly interfeysga ega.

## Asosiy imkoniyatlar
- PIN orqali kirish (admin/cashier rollari)
- Sessiya ochish/yopish va yakuniy hisobot
- Savdo (savat, to'lov turlari, delivery/pickup)
- Refund va oxirgi savdoni bekor qilish
- Kategoriya va mahsulotlarni boshqarish
- Chek sozlamalari va ESC/POS printerga chop etish
- Telegram xabarnomalari (sessiya start/end, hisobotlar)
- Hisobotlar (mahsulotlar va sessiyalar) + Excel/PDF eksport
- Backup/restore (SQLite DB nusxalash)

## Platforma
- Desktop: Windows va macOS

## Tezkor start
1. Flutter 3.10+ o'rnating.
2. `flutter pub get`
3. `flutter run -d windows` yoki `flutter run -d macos`

## Dastlabki foydalanuvchilar
Ilova birinchi ishga tushganda demo userlar yaratiladi:
- Admin: `0000`
- Cashier: `1111`

Ishlab chiqarishda darhol o'zgartiring: `Boshqaruv -> Userlar`.

## Sozlamalar
- **Chek**: korxona nomi, telefon, manzil, footer, printer nomi, logo path
- **Telegram**: bot token va chat ID (test xabari yuborish mumkin)
- **Backup/Restore**: DB faylini eksport/import qiladi

## Ma'lumotlar
- Lokal SQLite DB: `fast_foodcrm.db`
- DB fayli OS application support papkasida saqlanadi.
- Ochiq repo uchun DB faylini commit qilmang (ichida tokenlar bo'lishi mumkin).

## Texnologiyalar
- Flutter + Provider
- SQLite (`sqflite_common_ffi`)
- ESC/POS printer (`windows_printer`)
- Excel/PDF eksport (`excel`, `pdf`)

## Litsenziya
TBD
