const express = require("express");

const router = express.Router();

const qrController = require("./qr.controller");

// Use the same middleware imports as assignment.routes.js
const authenticate = require("../../middleware/auth.middleware");
const authorize = require("../../middleware/role.middleware");

router.use(authenticate);

// Generate employee QR code
router.post(
  "/employees/:employeeId/generate",
  authorize("ADMIN", "INVENTORY_MANAGER"),
  qrController.generateEmployeeQRCode
);

// Retrieve employee QR code
router.get(
  "/employees/:employeeId",
  authorize("ADMIN", "INVENTORY_MANAGER"),
  qrController.getEmployeeQRCode
);

router.post(
  "/scan",
  authenticate,
  authorize("ADMIN", "INVENTORY_MANAGER", "VIEWER"),
  qrController.scanEmployeeQRCode
);

router.use(authenticate);

module.exports = router;