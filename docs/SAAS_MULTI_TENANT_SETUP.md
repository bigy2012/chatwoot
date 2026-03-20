# คู่มือตั้งค่า Chatwoot เป็น SaaS แบบ Multi-Tenant

เอกสารนี้อธิบายวิธีตั้งค่า Chatwoot ให้ผู้อื่นสามารถสมัครสมาชิกเข้ามาใช้เป็นธุรกิจของตนเอง โดย**ข้อมูลของแต่ละธุรกิจแยกจากกันอย่างสมบูรณ์** ไม่ปะปนกัน

---

## ภาพรวม

- **Account** = 1 ธุรกิจ/บริษัท
- **แต่ละ Account มีข้อมูลแยกกัน**: แชท, ลูกค้า (contacts), Inbox, สารสนเทศ
- **ผู้ใช้ 1 คนสามารถเป็นสมาชิกหลาย Account** ได้ และสลับระหว่าง Account ได้จาก Sidebar

---

## การแยกข้อมูล (Data Isolation)

| ข้อมูล | การแยก |
|--------|--------|
| Conversations (แชท) | แยกตาม `account_id` |
| Contacts (ลูกค้า) | แยกตาม account |
| Inboxes | แยกตาม account |
| Messages | แยกตาม conversation → account |
| Web Widget | แต่ละ account มี widget ของตัวเอง |

**สรุป**: บริษัท A ไม่เห็นข้อมูลของบริษัท B เลย และในทางกลับกัน

---

## ขั้นตอนการตั้งค่า

### 1. เปิดใช้งาน Account Signup (จำเป็น)

ให้ผู้ใช้สมัครและสร้าง Account ใหม่ได้

แก้ไขในไฟล์ `.env`:

```bash
# เปลี่ยนจาก false เป็น true
ENABLE_ACCOUNT_SIGNUP=true
```

หรือตั้งค่าผ่าน **Super Admin** → **Installation Configs** → หา `ENABLE_ACCOUNT_SIGNUP` → เปลี่ยนเป็น `true`

> **หมายเหตุ**: ค่าใน `InstallationConfig` (ฐานข้อมูล) จะ override ค่าใน `.env` เสมอ ถ้าตั้งค่าใน .env แล้วปุ่มสมัครยังไม่แสดง ให้แก้ผ่าน Super Admin หรือ Rails console แทน

---

### 2. ตั้งค่า FRONTEND_URL (จำเป็น)

ต้องชี้ไปที่โดเมนจริงที่ผู้ใช้เข้าถึงได้

```bash
FRONTEND_URL=https://your-domain.com
```

ถ้าใช้ local หรือ dev:

```bash
FRONTEND_URL=http://localhost:3000
```

---

### 3. ตั้งค่า Email (แนะนำสำหรับ Production)

ต้องตั้งค่า SMTP เพื่อส่งอีเมลยืนยันตัวตนและแจ้งเตือน

```bash
MAILER_SENDER_EMAIL=YourBrand <noreply@your-domain.com>
SMTP_ADDRESS=smtp.example.com
SMTP_PORT=587
SMTP_USERNAME=your-smtp-username
SMTP_PASSWORD=your-smtp-password
SMTP_AUTHENTICATION=plain
SMTP_ENABLE_STARTTLS_AUTO=true
```

---

### 4. ป้องกัน Bot ด้วย hCaptcha (แนะนำอย่างยิ่ง)

เพื่อลดการสมัครปลอมและ spam

1. สมัครที่ [hCaptcha](https://www.hcaptcha.com/)
2. สร้าง Site และรับ **Site Key** กับ **Secret Key**
3. ตั้งค่าใน `.env` หรือ Super Admin → Installation Configs:

```bash
HCAPTCHA_SITE_KEY=your_site_key
HCAPTCHA_SERVER_KEY=your_secret_key
```

ถ้าไม่ตั้งค่า hCaptcha หน้ายืมอาจยังแสดงอยู่ แต่ validation จะข้ามไป

---

### 5. (ตัวเลือก) ให้ผู้ใช้สร้าง Account ใหม่จาก Dashboard

ถ้าต้องการให้ผู้ใช้ที่ login แล้วสร้าง Account เพิ่มได้

```bash
CREATE_NEW_ACCOUNT_FROM_DASHBOARD=true
```

ตั้งค่าผ่าน Super Admin → Installation Configs ได้เช่นกัน

---

### 6. (ตัวเลือก) Branding / White-label

ปรับให้ตรงกับแบรนด์ของคุณ:

| ตัวแปร | คำอธิบาย |
|--------|----------|
| `INSTALLATION_NAME` | ชื่อที่แสดงบนแอป (เช่น "Your Brand Support") |
| `BRAND_URL` | URL ของเว็บไซต์คุณ |
| `LOGO`, `LOGO_THUMBNAIL` | โลโก้ (แก้ผ่าน Super Admin) |
| `TERMS_URL` | URL ข้อกำหนดการใช้งาน |
| `PRIVACY_URL` | URL นโยบายความเป็นส่วนตัว |

ตั้งค่าส่วนใหญ่ได้ที่ Super Admin → Installation Configs

---

### 7. (ตัวเลือก) จำกัดโดเมนอีเมลที่สมัครได้

บล็อกอีเมลฟรีหรือโดเมนที่ไม่ต้องการ:

ตั้งค่า `BLOCKED_EMAIL_DOMAINS` ใน Super Admin → Installation Configs (รูปแบบ JSON หรือรายการ)

---

## สรุปตัวแปรสำคัญใน .env

```bash
# ===== จำเป็นสำหรับ SaaS =====
ENABLE_ACCOUNT_SIGNUP=true
FRONTEND_URL=https://your-domain.com

# ===== แนะนำ =====
HCAPTCHA_SITE_KEY=your_site_key
HCAPTCHA_SERVER_KEY=your_secret_key
CREATE_NEW_ACCOUNT_FROM_DASHBOARD=true

# ===== Email (ต้องมีสำหรับ Production) =====
MAILER_SENDER_EMAIL=YourBrand <noreply@your-domain.com>
SMTP_ADDRESS=smtp.example.com
SMTP_PORT=587
SMTP_USERNAME=...
SMTP_PASSWORD=...
```

---

## หลังตั้งค่าแล้ว

1. **Restart** Chatwoot (หรือ containers ถ้าใช้ Docker)
2. ผู้ใช้ใหม่เข้า URL หลัก (เช่น `https://your-domain.com`) จะเห็นปุ่ม **Sign Up**
3. หลังสมัคร จะสร้าง **Account ใหม่** พร้อม **User** เป็น Administrator ของ Account นั้น
4. แต่ละ Account แยกข้อมูลกันโดยอัตโนมัติ

---

## Super Admin

- เข้าได้ที่ `/super_admin` (ต้อง login ด้วย User ที่เป็น `SuperAdmin`)
- ใช้จัดการ Accounts ทั้งหมด, Installation Configs, Users ได้
- ใช้ seed Super Admin คนแรก: `bundle exec rails db:seed` (ดูรายละเอียดใน `db/seeds.rb`)

---

## Flow สำหรับผู้ใช้ปลายทาง

1. เข้าเว็บคุณ → กด **Sign Up**
2. กรอกอีเมล, รหัสผ่าน, ชื่อ Account (ธุรกิจ)
3. ยืนยันอีเมล (ถ้าเปิดใช้)
4. Login → เห็น Dashboard ของ Account ของตนเองเท่านั้น
5. ตั้งค่า Inbox (Web Widget, Email, ฯลฯ) สำหรับธุรกิจของตน
6. แนะนำ widget ให้ลูกค้าใช้แชทกับธุรกิจของตน

---

## โมเดล SaaS แบบแพ็คเกจ (จำกัดตาม Plan)

ถ้าต้องการให้ลูกค้า**ซื้อแพ็คเกจ**ก่อนสมัคร และแต่ละแพ็คมี**ข้อจำกัด** เช่น:

| แพ็ค | จำนวน Tenant | ช่องทางที่ใช้ได้ |
|------|--------------|------------------|
| **Starter** | 1 | Facebook, Instagram |
| **Pro** | 3 | Facebook, Instagram, TikTok, Google, Email |
| **Pro Plus** | Unlimited | ทุกช่องทาง |

Flow ที่ต้องการ: **Landing page** → เลือกแพ็ค → **ซื้อ** → **สมัคร** → ใช้งานได้ทันที

---

### สถานะฟีเจอร์ใน Chatwoot ปัจจุบัน

| ความต้องการ | สถานะ | หมายเหตุ |
|-------------|--------|----------|
| จำกัดจำนวน Tenant ต่อ User (1/3/Unlimited) | ❌ ไม่มี | ต้องพัฒนาต่อ |
| จำกัด Channel ตาม Plan | ⚠️ บางส่วน | มี feature flags (`channel_facebook`, `channel_instagram`, `channel_email`, `channel_tiktok`) ต้องกำหนด config เอง |
| Landing page มี pricing + ปุ่มซื้อ | ✅ มี | `/pricing` หรือ `/landing` |
| Flow ซื้อ → สมัคร → ใช้งาน | ❌ ไม่มี | ตอนนี้คือสมัครฟรีก่อน แล้ว upgrade ใน dashboard |
| Stripe billing / subscription | ✅ มี | Enterprise Edition (`CHATWOOT_CLOUD_PLANS`, Stripe webhooks) |

---

### หน้า Landing / Pricing

มีหน้า Landing แสดงแพ็คเกจและปุ่มซื้อแล้ว:

- **URL**: `/pricing` หรือ `/landing`
- **แพ็คเริ่มต้น**: Starter (฿999), Pro (฿2,499), Pro Plus (฿4,999)
- **ปรับแต่ง**: แก้ `app/controllers/landing_controller.rb` method `default_plans`
- **Custom config**: สร้าง `InstallationConfig` ชื่อ `LANDING_PLANS` (Array ของ plan objects) เพื่อ override

---

### สิ่งที่มีอยู่แล้วและนำมาใช้ได้

- Multi-tenancy, แยกข้อมูลตาม Account
- Stripe integration (Enterprise)
- Feature flags สำหรับจำกัด Channel
- จำกัด agents, inboxes ตาม plan
- Signup พร้อมสร้าง Account

---

### สิ่งที่ต้องพัฒนาต่อ

1. **จำกัดจำนวน Tenant ต่อ User** – เช็คก่อนสร้าง Account ว่า User มี Account กี่อันแล้วตาม plan
2. ~~**Landing page**~~ – มีแล้วที่ `/pricing` หรือ `/landing` (แก้ไขแพ็คได้ใน `LandingController`)
3. **Stripe Checkout** – เชื่อม landing กับ Stripe, เก็บ plan ที่ซื้อ
4. **Post-payment flow** – หลังชำระเงิน → ส่งไป signup/activation พร้อม plan ที่ซื้อ
5. **จำกัด Channel ตาม Plan** – ปรับ config `CHATWOOT_CLOUD_PLANS` / `CHATWOOT_CLOUD_PLAN_FEATURES` ให้ตรงกับ Starter, Pro, Pro Plus

---

## แก้ปัญหา: ปุ่มสมัครสมาชิกไม่แสดง

### สาเหตุที่พบบ่อย

1. **ค่าจาก InstallationConfig (DB) override .env**  
   ค่าในฐานข้อมูลมี 우선เหนือ `.env` — ถ้ามี record เดิมเป็น `false` การเปลี่ยนใน .env จะไม่มีผล

2. **ตำแหน่งปุ่ม**  
   ปุ่ม "Create new account" อยู่ที่**หน้า Login** เท่านั้น (ใต้หัวข้อ ตรงข้อความ "OR") ไม่ได้อยู่ที่หน้าแรก

### วิธีแก้

**วิธีที่ 1: แก้ผ่าน Super Admin**
1. Login ด้วย SuperAdmin
2. เข้า `/super_admin` → Installation Configs
3. หา `ENABLE_ACCOUNT_SIGNUP` → เปลี่ยนเป็น `true` → บันทึก

**วิธีที่ 2: แก้ผ่าน Rails Console**
```bash
# ถ้าใช้ Docker:
docker compose exec rails bundle exec rails runner "
  config = InstallationConfig.find_or_initialize_by(name: 'ENABLE_ACCOUNT_SIGNUP')
  config.value = true
  config.save!
  GlobalConfig.clear_cache
  puts 'Done!'
"
```

**วิธีที่ 3: ลองเข้าหน้าสมัครโดยตรง**
- เข้า `/app/login` เพื่อดูปุ่ม "Create new account"
- หรือเข้า `/app/auth/signup` โดยตรง (ถ้า signup เปิดอยู่ จะเห็นหน้าสมัคร)

### หลังแก้แล้ว

- รีเฟรชหน้า Login (หรือเปิด incognito) เพราะ `chatwootConfig` ถูกฝังใน HTML ตอนโหลดหน้า
- Restart Rails/Sidekiq ถ้ายังไม่ขึ้น

---

## เช็คลิสต์ก่อนใช้งานจริง

**แบบพื้นฐาน (Signup ฟรี)**

- [ ] `ENABLE_ACCOUNT_SIGNUP=true`
- [ ] `FRONTEND_URL` ชี้ไปที่โดเมนจริง
- [ ] SMTP ตั้งค่าแล้วและทดสอบส่งอีเมลได้
- [ ] hCaptcha ตั้งค่าแล้ว (แนะนำ)
- [ ] มี Super Admin สำหรับดูแลระบบ
- [ ] `SECRET_KEY_BASE` ใช้ค่าที่ปลอดภัย (ใช้ `rake secret` สร้าง)

**แบบแพ็คเกจ (ต้องใช้ Enterprise + พัฒนาต่อ)**

- [ ] ใช้ Chatwoot Enterprise Edition
- [ ] ตั้งค่า Stripe + `CHATWOOT_CLOUD_PLANS`
- [ ] พัฒนา Landing page + flow ซื้อก่อนสมัคร
- [ ] พัฒนา logic จำกัด tenant และ channel ตาม plan

---

## อ้างอิง

- [Chatwoot Environment Variables](https://www.chatwoot.com/docs/self-hosted/configuration/environment-variables/)
- [Chatwoot Deployment](https://www.chatwoot.com/deploy)
- [Enterprise Billing (Stripe)](https://chatwoot.com/docs/self-hosted/configuration/environment-variables/#enterprise-variables)
