const express = require('express');
const router = express.Router();
const cashClosingController = require('../controllers/cashClosingController');

router.post('/', cashClosingController.createCashClosing);
router.get('/', cashClosingController.getAllCashClosings);
router.get('/:id', cashClosingController.getCashClosingById);

module.exports = router;