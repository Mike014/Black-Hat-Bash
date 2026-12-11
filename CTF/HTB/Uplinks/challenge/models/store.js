const bcrypt = require('bcryptjs');
const sanitizeHtml = require('sanitize-html');

const users = new Map();
const tickets = [];
let nextTicket = 10042;

const cleanOptions = {
    allowedTags: ['b', 'i', 'strong', 'em', 'p', 'br', 'code'],
    allowedAttributes: {}
};

function sanitizeMessage(message) {
    return sanitizeHtml(String(message || ''), cleanOptions);
}

async function createUser({ username, password, account }) {
    users.set(username, {
        password: await bcrypt.hash(password, 10),
        account,
        role: 'Customer'
    });
}

async function verifyUser(username, password) {
    const user = users.get(username);
    if (!user || !await bcrypt.compare(password, user.password)) return null;
    return { username, account: user.account, role: user.role };
}

function hasUser(username) {
    return users.has(username);
}

function listUserTickets(username) {
    return tickets.filter(ticket => ticket.owner === username);
}

function findUserTicket(username, id) {
    return tickets.find(ticket => ticket.id === id && ticket.owner === username);
}

function findTicket(id) {
    return tickets.find(ticket => ticket.id === id);
}

function createTicket(user, data) {
    const ticket = {
        id: nextTicket++,
        owner: user.username,
        account: user.account,
        subject: data.subject,
        issueType: data.issueType,
        affectedService: data.affectedService || 'Home fiber',
        priority: data.priority || 'Normal',
        serviceAddress: data.serviceAddress || 'Not provided',
        routerModel: data.routerModel || 'Not provided',
        contactMethod: data.contactMethod || 'Portal reply',
        status: 'Open',
        reviewed: false,
        messages: [{
            author: user.username,
            body: sanitizeMessage(data.message),
            created: new Date().toISOString()
        }]
    };
    tickets.push(ticket);
    return ticket;
}

function addMessage(ticket, author, message) {
    ticket.messages.push({
        author,
        body: sanitizeMessage(message),
        created: new Date().toISOString()
    });
}

module.exports = {
    cleanOptions,
    createUser,
    verifyUser,
    hasUser,
    listUserTickets,
    findUserTicket,
    findTicket,
    createTicket,
    addMessage
};
