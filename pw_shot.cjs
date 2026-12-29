const pw = require('C:/Users/Jorda/AppData/Local/npm-cache/_npx/e41f203b7505f1fb/node_modules/playwright');
const { chromium } = pw;
(async () => {
  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage();
  await page.setViewportSize({ width: 1280, height: 720 });
  await page.goto('file:///C:/Users/Jorda/Documents/GitHub/minecraft-client/game.html');
  await page.waitForTimeout(2000);
  await page.click('text=Click to Play');
  await page.waitForTimeout(6000);
  await page.screenshot({ path: 'C:/Users/Jorda/Documents/GitHub/minecraft-client/ss_final.png' });
  await browser.close();
  console.log('done');
})();
