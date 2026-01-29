const http = require('http');
const hostname = '0.0.0.0'; // Listen on all network interfaces
const port = 3000;
const server = http.createServer((req, res) => {
  // Set the response HTTP header with a 200 OK status and plain text content type
  res.writeHead(200, { 'Content-Type': 'text/plain' });
  // Send the response body "Hello World"
  res.end('Hello World!\n');
});
server.listen(port, hostname, () => {
  console.log(`Server running at http://${hostname}:${port}/`);
});
