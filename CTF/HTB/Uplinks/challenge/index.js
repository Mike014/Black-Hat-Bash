const express = require('express');
const session = require('express-session');
const crypto = require('crypto');
const path = require('path');
const cookieParser = require('cookie-parser');
const routes = require('./routes');

const app = express();

app.set('view engine', 'ejs');
app.set('views', path.join(__dirname, 'views'));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(cookieParser());
app.get('/vendor/vue.esm-browser.prod.js', (req, res) => {
    res.sendFile(require.resolve('vue/dist/vue.esm-browser.prod.js'));
});
app.use(express.static(path.join(__dirname, 'static')));
app.use(session({
    secret: crypto.randomBytes(32).toString('hex'),
    resave: false,
    saveUninitialized: false,
    cookie: { httpOnly: true }
}));
app.use(routes);

app.listen(1337, '0.0.0.0', () => console.log('LineWave customer portal listening on :1337'));
