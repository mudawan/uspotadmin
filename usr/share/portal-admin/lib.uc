'use strict';
let fs = require('fs');
let uci = require('uci').cursor();
let ubus = require('ubus').connect();
const SPOT = 'captive';

function users() {
	let out = [];
	uci.foreach('uspot', 'credentials', (d) => { if (d.uspot == SPOT) push(out, d); });
	return out;
}
function find(name) {
	for (let u in users())
		if (u.username == name)
			return u;
	return null;
}
function clients() { return ubus.call('uspot', 'client_get', { uspot: SPOT }) || {}; }
function online(name) {
	let out = [];
	for (let mac, c in clients())
		if (c.username == name)
			push(out, mac);
	return out;
}
function kick(name) {
	for (let mac in online(name))
		ubus.call('uspot', 'client_remove', { uspot: SPOT, address: mac });
}
function random(n) {
	const abc = 'abcdefghijkmnpqrstuvwxyz23456789';
	let f = fs.open('/dev/urandom', 'r'), raw = f.read(n), s = '';
	f.close();
	for (let i = 0; i < n; i++)
		s += substr(abc, ord(raw, i) % length(abc), 1);
	return s;
}
function esc(s) {
	return replace(`${s ?? ''}`, /[&<>"']/g, (c) => `&#${ord(c)};`);
}
function decode(s) {
	return replace(replace(s, /\+/g, ' '), /%([0-9A-Fa-f][0-9A-Fa-f])/g, (m, h) => chr(hex(h)));
}
function form() {
	let out = {}, n = +(getenv('CONTENT_LENGTH') || 0), body = '';
	if (getenv('REQUEST_METHOD') != 'POST' || n < 1 || n > 20000)
		return out;
	while (length(body) < n) {
		let chunk = fs.stdin.read(n - length(body));
		if (!chunk)
			break;
		body += chunk;
	}
	for (let pair in split(body, '&')) {
		let i = index(pair, '=');
		if (i > 0)
			out[substr(pair, 0, i)] = decode(substr(pair, i + 1));
	}
	return out;
}
function set(section, values) {
	for (let k, v in values)
		uci.set('uspot', section, k, v);
}
function add(values) {
	let s = uci.add('uspot', 'credentials');
	set(s, { uspot: SPOT, ...values });
	return s;
}
const goodname = (s) => !!match(s || '', /^[A-Za-z0-9._-]{1,32}$/);
const goodpass = (s) => !!match(s || '', /^[A-Za-z0-9]{8,32}$/);
function page(title, body) {
	print('<!DOCTYPE html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">');
	print('<title>', title, '</title><style>body{margin:0;background:#eaf4fb;font-family:system-ui,sans-serif;color:#12263f}main{max-width:640px;margin:16px auto;padding:20px;background:#fff;border-radius:12px}h1{font-size:1.2rem;color:#0b3d7a}input:not([type=checkbox]),select,textarea,button{box-sizing:border-box;width:100%;padding:10px;margin:4px 0;border:1px solid #9bb7d4;border-radius:8px;font-size:1rem}button{background:#0b3d7a;color:#fff;border:0}.msg{color:#a40000;font-weight:bold}details{border-top:1px solid #ccd;padding:8px 0}summary{cursor:pointer}pre{background:#f2f6fa;padding:8px;overflow:auto}</style>');
	print('<main><h1>Al Rehman School, Talagang<br>', title, '</h1>', body, '</main>');
}
return { SPOT, uci, users, find, clients, online, kick, random, esc, form, set, add, goodname, goodpass, page };
