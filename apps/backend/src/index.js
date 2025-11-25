const express = require('express');
const cors = require('cors');

const PORT = process.env.PORT || 4000;

const app = express();
app.use(cors());
app.use(express.json());

app.get('/health', (req, res) => {
  res.json({ status: 'ok', service: 'test-backend' });
});

app.get('/api/message', (req, res) => {
  res.json({
    message: 'Hello from the backend!',
    timestamp: new Date().toISOString()
  });
});

app.listen(PORT, () => {
  console.log(`Backend listening on port ${PORT}`);
});
