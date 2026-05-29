/**
 * PODDIUM API BRIDGE (Node.js / Express)
 * This runs on your VPS and coordinates the self-hosted services.
 */

const express = require('express');
const { Client } = require('pg'); // PostgreSQL
const Minio = require('minio'); // MinIO
const axios = require('axios'); // For Mattermost/ntfy API calls

const app = express();
app.use(express.json());

// 1. PostgreSQL Connection
const pgClient = new Client({
  connectionString: 'postgresql://user:pass@localhost:5432/poddium'
});
pgClient.connect().catch(err => console.log('PostgreSQL not detected. Running in Demo Mode (Mock data only).'));

// 2. MinIO Client
const minioClient = new Minio.Client({
  endPoint: '127.0.0.1',
  port: 9000,
  useSSL: false,
  accessKey: 'your-access-key',
  secretKey: 'your-secret-key'
});

// --- API ENDPOINTS ---

// Fetch Interactive Board (PostgreSQL + Mattermost)
app.get('/api/board/:id', async (req, res) => {
  try {
    const result = await pgClient.query('SELECT * FROM interactions WHERE poddium_id = $1 ORDER BY created_at DESC', [req.params.id]);
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Post Interaction (Reaction/Upvote)
app.post('/api/board/:id/interact', async (req, res) => {
  const { user, type, content, timestamp } = req.body;
  try {
    // 1. Save to PostgreSQL
    await pgClient.query(
      'INSERT INTO interactions (poddium_id, username, type, content, board_timestamp) VALUES ($1, $2, $3, $4, $5)',
      [req.params.id, user, type, content, timestamp]
    );

    // 2. Sync to Mattermost for community chat visibility
    await axios.post('http://localhost:8065/hooks/your-webhook-id', {
      text: `[${user}] ${type == 'upvote' ? '👍' : '💬'}: ${content}`
    });

    res.status(201).json({ status: 'success' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Get MinIO Presigned URL for Flutter Upload
app.get('/api/storage/url/:filename', async (req, res) => {
  minioClient.presignedPutObject('poddium-assets', req.params.filename, 24 * 60 * 60, (err, url) => {
    if (err) return res.status(500).send(err);
    res.json({ url });
  });
});

// --- POSTGRESQL ENDPOINTS ---

// Fetch User Profile
app.get('/api/user/profile/:userId', async (req, res) => {
  try {
    const result = await pgClient.query('SELECT * FROM users WHERE user_id = $1', [req.params.userId]);
    if (result.rows.length > 0) {
      res.json(result.rows[0]);
    } else {
      res.status(404).json({ error: 'User not found' });
    }
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Update User Profile
app.put('/api/user/profile/:userId', async (req, res) => {
  const { display_name, bio, region } = req.body;
  try {
    await pgClient.query(
      'INSERT INTO users (user_id, display_name, bio, region) VALUES ($1, $2, $3, $4) ON CONFLICT (user_id) DO UPDATE SET display_name = $2, bio = $3, region = $4',
      [req.params.userId, display_name, bio, region]
    );
    res.json({ status: 'success' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Place Order
app.post('/api/orders/place', async (req, res) => {
  const { user_id, poddium_id, item_name, price, type } = req.body;
  try {
    await pgClient.query(
      'INSERT INTO orders (user_id, poddium_id, item_name, price, order_type) VALUES ($1, $2, $3, $4, $5)',
      [user_id, poddium_id, item_name, price, type]
    );
    res.status(201).json({ status: 'order_placed' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Fetch Creator Earnings
app.get('/api/creator/:creatorId/earnings', async (req, res) => {
  try {
    const orders = await pgClient.query(
      'SELECT * FROM orders WHERE poddium_id IN (SELECT poddium_id FROM poddiums WHERE creator_id = $1) ORDER BY created_at DESC',
      [req.params.creatorId]
    );
    const total = await pgClient.query(
      'SELECT SUM(price) as total_revenue FROM orders WHERE poddium_id IN (SELECT poddium_id FROM poddiums WHERE creator_id = $1)',
      [req.params.creatorId]
    );
    res.json({
      total_revenue: total.rows[0].total_revenue || 0,
      orders: orders.rows
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// --- BRAND THEME ENDPOINTS ---

// Fetch Brand Theme
app.get('/api/creator/:creatorId/theme', async (req, res) => {
  try {
    const result = await pgClient.query('SELECT * FROM brand_themes WHERE creator_id = $1', [req.params.creatorId]);
    if (result.rows.length > 0) {
      res.json(result.rows[0]);
    } else {
      // Return default if not found
      res.json({
        creator_id: req.params.creatorId,
        primary_color: 0xFF8B5CF6,
        secondary_color: 0xFFFDE047,
        gradient_colors: [0xFF8B5CF6, 0xFFD946EF],
        font_family: 'Montserrat',
        glass_opacity: 0.1
      });
    }
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Update/Create Brand Theme
app.put('/api/creator/:creatorId/theme', async (req, res) => {
  const { primary_color, secondary_color, gradient_colors, font_family, glass_opacity } = req.body;
  try {
    await pgClient.query(
      'INSERT INTO brand_themes (creator_id, primary_color, secondary_color, gradient_colors, font_family, glass_opacity) VALUES ($1, $2, $3, $4, $5, $6) ON CONFLICT (creator_id) DO UPDATE SET primary_color = $2, secondary_color = $3, gradient_colors = $4, font_family = $5, glass_opacity = $6',
      [req.params.creatorId, primary_color, secondary_color, gradient_colors, font_family, glass_opacity]
    );
    res.json({ status: 'success' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// --- TIPS & BOOSTS ENDPOINTS ---

app.post('/api/tips/send', async (req, res) => {
  const { creator_id, amount, boost_type } = req.body;
  try {
    await pgClient.query(
      'INSERT INTO tips (creator_id, amount, boost_type) VALUES ($1, $2, $3)',
      [creator_id, amount, boost_type]
    );
    res.status(201).json({ status: 'tip_sent' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// --- POLLS ENDPOINTS ---

app.post('/api/polls/create', async (req, res) => {
  const { creator_id, question, options } = req.body;
  try {
    const result = await pgClient.query(
      'INSERT INTO polls (creator_id, question, options) VALUES ($1, $2, $3) RETURNING poll_id',
      [creator_id, question, JSON.stringify(options)]
    );
    res.status(201).json({ poll_id: result.rows[0].poll_id });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post('/api/polls/:pollId/vote', async (req, res) => {
  const { option_index } = req.body;
  try {
    await pgClient.query(
      'UPDATE polls SET votes = jsonb_set(votes, $1, (COALESCE(votes->$2, \'0\')::int + 1)::text::jsonb) WHERE poll_id = $3',
      [`{${option_index}}`, option_index.toString(), req.params.pollId]
    );
    res.json({ status: 'vote_recorded' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// --- EDGE FEED ENDPOINTS ---

app.get('/api/feed/regional', async (req, res) => {
  const { region } = req.query;
  try {
    // In a real app, this would query PostgreSQL with a WHERE region = $1
    // For demo, returning mock regional creators
    const mockRegionalCreators = [
      { id: '1', name: 'Downtown Jazz', region: region, type: 'Audio', listeners: 1200, image: 'https://images.unsplash.com/photo-1511192336575-5a79af67a629?w=800' },
      { id: '2', name: 'Silicon Valley Insider', region: region, type: 'Video', listeners: 850, image: 'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=800' },
      { id: '3', name: 'Local Beats & Eats', region: region, type: 'VOD', listeners: 3400, image: 'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=800' },
    ];
    res.json(mockRegionalCreators);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.listen(3000, () => console.log('PODDIUM Bridge listening on port 3000'));
