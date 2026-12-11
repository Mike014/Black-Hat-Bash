const crypto = require('crypto');
const fs = require('fs');
const path = require('path');

const sessionToken = fs.readFileSync(path.join(__dirname, '..', 'flag.txt'), 'utf8').trim();
const accessToken = crypto.createHash('sha256')
    .update(`linewave-agent-console:${sessionToken}`)
    .digest('hex');

module.exports = {
    accessCookie: 'agent_access',
    accessToken,
    sessionCookie: 'session_token',
    sessionToken
};
