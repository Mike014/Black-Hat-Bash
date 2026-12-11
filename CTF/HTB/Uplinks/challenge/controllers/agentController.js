const store = require('../models/store');

function showTicket(req, res) {
    const ticket = store.findTicket(Number(req.params.id));
    if (!ticket) return res.status(404).send('Ticket not found');
    res.render('agent_ticket', { ticket });
}

function reply(req, res) {
    const ticket = store.findTicket(Number(req.params.id));
    if (!ticket) return res.status(404).json({ error: 'Ticket not found' });
    store.addMessage(ticket, 'network.care.agent', req.body.message);
    res.json({ ok: true });
}

module.exports = {
    showTicket,
    reply
};
