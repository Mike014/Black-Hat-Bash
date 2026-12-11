const store = require('../models/store');
const visit = require('../bot');

function dashboard(req, res) {
    res.render('dashboard', {
        user: req.session.user,
        tickets: store.listUserTickets(req.session.user.username),
        error: null
    });
}

function legacyDashboard(req, res) {
    res.redirect('/support');
}

async function create(req, res) {
    const { subject, message } = req.body;
    const issueType = req.body.issueType || req.body.category;
    if (!subject || !issueType || !message) {
        return res.render('dashboard', {
            user: req.session.user,
            tickets: store.listUserTickets(req.session.user.username),
            error: 'Subject, issue type, and message are required'
        });
    }

    const ticket = store.createTicket(req.session.user, {
        ...req.body,
        issueType
    });
    setTimeout(() => visit(ticket.id).then(() => { ticket.reviewed = true; }).catch(() => {}), 700);
    res.redirect(`/tickets/${ticket.id}`);
}

function show(req, res) {
    const ticket = store.findUserTicket(req.session.user.username, Number(req.params.id));
    if (!ticket) return res.status(404).send('Ticket not found');
    res.render('ticket', { user: req.session.user, ticket });
}

function messages(req, res) {
    const ticket = store.findUserTicket(req.session.user.username, Number(req.params.id));
    if (!ticket) return res.status(404).json({ error: 'Ticket not found' });
    res.json(ticket.messages);
}

function addCustomerMessage(req, res) {
    const ticket = store.findUserTicket(req.session.user.username, Number(req.params.id));
    if (!ticket) return res.status(404).json({ error: 'Ticket not found' });
    store.addMessage(ticket, req.session.user.username, req.body.message);
    res.json({ ok: true });
}

module.exports = {
    dashboard,
    legacyDashboard,
    create,
    show,
    messages,
    addCustomerMessage
};
