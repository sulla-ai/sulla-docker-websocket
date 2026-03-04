// server.js
const express = require('express');
const WebSocket = require('ws');
const http = require('http');

const app = express();
const server = http.createServer(app);
const wss = new WebSocket.Server({ server });

app.use(express.static('www'));
app.get('/', (req, res) => res.sendFile(__dirname + '/www/ws-test.html'));

wss.on('connection', (ws) => {
  ws.subscribed = new Set(); // per-client channels

  ws.on('message', (raw) => {
    try {
      const msg = JSON.parse(raw.toString());

      // Handle subscription
      if (msg.type === 'subscribe') {
        ws.subscribed.add(msg.channel);
        console.log(`Client subscribed to ${msg.channel}`);
        return;
      }

      // Client-to-client ack — just absorb, don't broadcast
      if (msg.type === 'ack') {
        return;
      }

      // Normal message: require channel
      const channel = msg.channel;
      if (!channel) {
        ws.send(JSON.stringify({ error: 'Missing channel' }));
        return;
      }

      // Server ack: tell the sender we received the message
      if (msg.id) {
        ws.send(JSON.stringify({
          type: 'ack',
          originalId: msg.id,
          channel: channel,
          timestamp: Date.now(),
        }));
      }

      console.log(`Received on ${channel}:`, msg);

      // Broadcast only to subscribers of this channel
      wss.clients.forEach(client => {
        if (
          client.readyState === WebSocket.OPEN &&
          client.subscribed.has(channel)
        ) {
          client.send(JSON.stringify(msg));
        }
      });
    } catch (e) {
      console.error('Invalid message:', raw);
    }
  });

  ws.on('close', () => console.log('Client disconnected'));
});

server.listen(8080, () => console.log('Listening on :8080'));