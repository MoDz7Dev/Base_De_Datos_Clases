const express = require('express');
const router = express.Router();
const saleController = require('../controllers/saleController');

router.post('/', saleController.createSale);
router.get('/', saleController.getAllSales);
router.get('/summary', saleController.getSalesSummary);
// Debe ir ANTES de '/:id' para que no lo capture esa ruta.
router.get('/next-number', saleController.getNextSaleNumber);
router.get('/:id', saleController.getSaleById);
router.patch('/:id/void', saleController.voidSale);

module.exports = router;