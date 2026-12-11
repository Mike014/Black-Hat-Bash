const store = require('../models/store');

function landing(req, res) {
    if (req.session.user) return res.redirect('/support');
    res.render('landing');
}

function registerForm(req, res) {
    res.render('register', { error: null });
}

async function register(req, res) {
    const { username, password, account } = req.body;
    if (!username || !password || !account) return res.render('register', { error: 'All fields are required' });
    if (password.length < 8) return res.render('register', { error: 'Password must be at least 8 characters' });
    if (store.hasUser(username)) return res.render('register', { error: 'Username already taken' });
    await store.createUser({ username, password, account });
    res.redirect('/login');
}

function loginForm(req, res) {
    res.render('login', { error: null });
}

async function login(req, res) {
    const { username, password } = req.body;
    const user = await store.verifyUser(username, password);
    if (!user) return res.render('login', { error: 'Invalid username or password' });
    req.session.user = user;
    res.redirect('/support');
}

function logout(req, res) {
    req.session.destroy(() => res.redirect('/'));
}

module.exports = {
    landing,
    registerForm,
    register,
    loginForm,
    login,
    logout
};
