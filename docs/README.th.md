[English](../README.md) · [한국어](../README.ko.md) · [日本語](README.ja.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Español (España)](README.es-ES.md) · [Español (Latinoamérica)](README.es-419.md) · [Português (Brasil)](README.pt-BR.md) · [Русский](README.ru.md) · [Polski](README.pl.md) · [Tiếng Việt](README.vi.md) · **ไทย** · [العربية](README.ar.md)

# ลันเชอร์ ANANTA

ลันเชอร์ไม่เป็นทางการสำหรับรัน ANANTA เวอร์ชัน Windows ด้วย Wine บน Mac ที่ใช้ชิป Apple ไม่เกี่ยวข้องกับ NetEase Games หรือ Naked Rain

**เกมจะเปิดตัววันที่ 15 มกราคม 2027 จึงยังไม่มีใครรู้ว่าจะรันได้หรือไม่ ตอนนี้เป็นเพียงส่วนพื้นฐานเท่านั้น**

## การติดตั้ง

ดาวน์โหลด `AnantaLauncher.dmg` จาก [Releases](https://github.com/SELCORE/ananta-launcher/releases) แล้วลากแอปไปที่โฟลเดอร์แอปพลิเคชัน แอปนี้ไม่ได้รับการรับรองจาก Apple การเปิดครั้งแรกจึงถูกบล็อก ให้ไปที่การตั้งค่าระบบ > ความเป็นส่วนตัวและความปลอดภัย แล้วกด "เปิดต่อไป" ต้องใช้ชิป Apple, macOS 14 ขึ้นไป และ Rosetta 2

## ทำอะไรได้บ้าง

- เตรียมเครื่องมือ (Silver Wine ประมาณ 300 MB) และสภาพแวดล้อม Windows และกู้คืนได้หากหยุดกลางคัน
- รันไฟล์ติดตั้ง PC ทางการที่คุณเลือก เปิดและปิดลันเชอร์ทางการ
- บอกว่าเกมมาพร้อมระบบป้องกันการโกงใดโดยดูจากชื่อไฟล์ ดูอย่างเดียวเท่านั้น
- ตั้งค่า Retina, Metal HUD, จำกัดเฟรม, เต็มหน้าจอ, ปุ่ม, อาร์กิวเมนต์ และบันทึกได้
- รองรับ 16 ภาษาเหมือนในเกม
- วิดีโอพื้นหลังจะดาวน์โหลดจากเว็บไซต์ทางการเมื่อเปิดครั้งแรก ไม่มีอยู่ในที่เก็บโค้ดนี้

## สิ่งที่ไม่ทำ

ไม่แก้ไขไฟล์เกม ไม่ปิด หลอก หรือหลบเลี่ยงระบบป้องกันการโกง และไม่ยุ่งกับข้อมูลเข้าสู่ระบบ ผู้ให้บริการเกมไม่รองรับ Mac บัญชีจึงอาจถูกระงับได้ ควรใช้บัญชีที่เสียไปได้

## การบิลด์

ต้องใช้ Xcode ดูโครงสร้างได้ใน [README ภาษาอังกฤษ](../README.md)

```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
swift test
./build-app.sh
./package.sh
```
