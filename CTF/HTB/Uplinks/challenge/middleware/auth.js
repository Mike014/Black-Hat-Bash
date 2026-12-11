const agent = require('../config/agent');

function requireAuth(req, res, next) {
    if (!req.session.user) return res.redirect('/login');
    next();
}

function requireApiAuth(req, res, next) {
    if (!req.session.user) return res.status(401).json({ error: 'Authentication required' });
    next();
}

function requireAgent(req, res, next) {
    if (req.cookies[agent.accessCookie] !== agent.accessToken) {
        return res.status(403).send('Agent console access required');
    }
    next();
}

module.exports = {
    requireAuth,
    requireApiAuth,
    requireAgent
};
