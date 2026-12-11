const express = require('express');
const auth = require('../controllers/authController');
const tickets = require('../controllers/ticketController');
const agent = require('../controllers/agentController');
const { requireAuth, requireApiAuth, requireAgent } = require('../middleware/auth');

const router = express.Router();

router.get('/', auth.landing);
router.get('/register', auth.registerForm);
router.post('/register', auth.register);
router.get('/login', auth.loginForm);
router.post('/login', auth.login);
router.get('/logout', auth.logout);

router.get('/dashboard', requireAuth, tickets.legacyDashboard);
router.get('/support', requireAuth, tickets.dashboard);
router.post('/tickets', requireAuth, tickets.create);
router.get('/tickets/:id', requireAuth, tickets.show);

router.get('/api/tickets/:id/messages', requireApiAuth, tickets.messages);
router.post('/api/tickets/:id/messages', requireApiAuth, tickets.addCustomerMessage);

router.get('/agent/tickets/:id', requireAgent, agent.showTicket);
router.post('/agent/tickets/:id/reply', requireAgent, agent.reply);

module.exports = router;
