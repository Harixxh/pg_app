const express = require('express');
const { getQuoteOfTheDay } = require('../services/quoteService');

const router = express.Router();

router.get('/today', (_req, res) => {
  const quote = getQuoteOfTheDay();
  res.json({ success: true, quote });
});

module.exports = router;
