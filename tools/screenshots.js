// Drives the web build of ScamGuard AI in a phone-sized Chromium and saves
// screenshots of the main screens (used for the docs and to verify the UI).
// Usage: node screenshots.js <base-url> <out-dir> <lang: ar|en> [scale]
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const [, , base = 'http://localhost:8765/', out = 'shots', lang = 'en', scaleArg = '1'] = process.argv;
const scale = Number(scaleArg);
fs.mkdirSync(out, { recursive: true });

const T = {
  en: {
    skip: 'Skip', message: 'Check a message', link: 'Check a link', analyze: 'Analyze now',
    learn: 'Learn', settings: 'Settings', history: 'History', home: 'Home',
    msg: 'URGENT: Your bank account has been suspended due to unusual activity. Verify your identity now at http://secure-bank-verify.xyz/login or your account will be closed!',
    url: 'http://paypa1-secure-login.top/account/verify',
    safe: 'Hey, are we still meeting at the library at 4? I will bring the notes for the exam.',
  },
  ar: {
    skip: 'تخطي', message: 'فحص رسالة', link: 'فحص رابط', analyze: 'افحص الآن',
    learn: 'تعلّم', settings: 'الإعدادات', history: 'السجل', home: 'الرئيسية',
    msg: 'مبروك! لقد ربحت جائزة 1,000,000 دينار من زين كاش. لاستلام جائزتك ارسل الرمز الذي وصلك على الرقم 07801234567 او اضغط على الرابط zaincash-prize.top/claim',
    url: 'https://apple-id-support.web.app/unlock',
    safe: 'هلو حبيبي، نلتقي بالمكتبة الساعة 4؟ راح أجيب الملخصات مال الامتحان.',
  },
}[lang];

async function main() {
  const browser = await chromium.launch();
  const context = await browser.newContext({
    viewport: { width: 390, height: 844 },
    deviceScaleFactor: scale,
    isMobile: true,
    hasTouch: true,
    locale: lang === 'ar' ? 'ar' : 'en-US',
  });
  const page = await context.newPage();
  const errors = [];
  page.on('pageerror', (e) => errors.push(String(e)));
  page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });

  await page.goto(base, { waitUntil: 'networkidle' });
  await page.waitForSelector('flt-semantics', { timeout: 60000 });
  await page.waitForTimeout(1500);
  const shot = async (name) => {
    await page.waitForTimeout(1400);
    await page.screenshot({ path: path.join(out, `${lang}_${name}.png`) });
    console.log('saved', name);
  };
  const tapText = async (text) => {
    const re = new RegExp(text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'));
    for (const role of ['button', 'tab', 'link', 'menuitem']) {
      const loc = page.getByRole(role, { name: re });
      if (await loc.count()) {
        await loc.first().click();
        await page.waitForTimeout(800);
        return;
      }
    }
    await page.getByText(text).last().click();
    await page.waitForTimeout(800);
  };
  const typeInto = async (text) => {
    const field = page.locator('textarea, input:not([type=submit]):not([type=hidden])').first();
    await field.click();
    await field.fill(text);
    await page.waitForTimeout(400);
  };

  await shot('01_onboarding');
  await tapText(T.skip);
  await shot('02_home');

  await tapText(T.message);
  await typeInto(T.msg);
  await shot('03_scan_message');
  await tapText(T.analyze);
  await page.waitForTimeout(1500);
  await shot('04_result_message');
  await page.mouse.wheel(0, 700);
  await shot('05_result_reasons');
  await page.mouse.wheel(0, 1400);
  await shot('06_result_text');
  await page.goBack().catch(() => {});
  await page.keyboard.press('Escape').catch(() => {});

  // back to home (pop result and scan screens)
  await page.goto(base, { waitUntil: 'networkidle' });
  await page.waitForSelector('flt-semantics', { timeout: 60000 });
  await page.waitForTimeout(1500);

  await tapText(T.link);
  await typeInto(T.url);
  await tapText(T.analyze);
  await page.waitForTimeout(1500);
  await shot('07_result_link');

  await page.goto(base, { waitUntil: 'networkidle' });
  await page.waitForSelector('flt-semantics', { timeout: 60000 });
  await page.waitForTimeout(1500);
  await tapText(T.message);
  await typeInto(T.safe);
  await tapText(T.analyze);
  await page.waitForTimeout(1500);
  await shot('08_result_safe');

  await page.goto(base, { waitUntil: 'networkidle' });
  await page.waitForSelector('flt-semantics', { timeout: 60000 });
  await page.waitForTimeout(1500);
  await shot('09_home_with_history');
  await tapText(T.history);
  await shot('10_history');
  await tapText(T.learn);
  await shot('11_learn');
  await tapText(T.settings);
  await shot('12_settings');

  if (errors.length) console.log('PAGE ERRORS:\n' + errors.join('\n'));
  await browser.close();
}

main().catch((e) => { console.error(e); process.exit(1); });
