const http = require('http');

const port = 3000;

http.createServer((rep, res) => {
	res.end('Hola desde mi primer Dockerfile');
}).listen(port, '0.0.0.0');

