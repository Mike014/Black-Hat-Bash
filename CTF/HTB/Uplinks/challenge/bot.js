const puppeteer = require('puppeteer');
const agent = require('./config/agent');

module.exports = async function visit(ticketId) {
    let browser;
    try {
        browser = await puppeteer.launch({
            headless: 'new',
            args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-gpu']
        });
        const page = await browser.newPage();
        await page.setCookie({
            name: agent.accessCookie,
            value: agent.accessToken,
            domain: '127.0.0.1',
            path: '/',
            httpOnly: true
        });
        await page.setCookie({
            name: agent.sessionCookie,
            value: agent.sessionToken,
            domain: '127.0.0.1',
            path: '/',
            httpOnly: false
        });
        await page.goto(`http://127.0.0.1:1337/agent/tickets/${ticketId}`, {
            waitUntil: 'networkidle0',
            timeout: 8000
        });
        await new Promise(resolve => setTimeout(resolve, 3000));
    } catch (_) {
    } finally {
        if (browser) await browser.close();
    }
};
