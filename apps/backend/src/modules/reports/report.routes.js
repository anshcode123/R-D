const express = require("express");
const router = express.Router();

const reportController = require("./report.controller");

// Import the same middleware paths used in assignment.routes.js
const authenticate = require("../../middleware/auth.middleware");
const authorize = require("../../middleware/role.middleware");

// Authentication required
router.use(authenticate);

// Only admin and inventory manager can access reports
router.get(
  "/status",
  authorize("ADMIN", "INVENTORY_MANAGER"),
  reportController.getReportsStatus
);

// Inventory summary report
router.get(
  "/inventory",
  authorize("ADMIN", "INVENTORY_MANAGER"),
  reportController.getInventorySummary
);

// Assignment summary report
router.get(
  "/assignments",
  authorize("ADMIN", "INVENTORY_MANAGER"),
  reportController.getAssignmentSummary
);

// Employee-wise inventory report
router.get(
  "/employees",
  authorize("ADMIN", "INVENTORY_MANAGER"),
  reportController.getEmployeeReports
);

// Activity report
router.get(
  "/activity",
  authorize("ADMIN", "INVENTORY_MANAGER"),
  reportController.getActivityReport
);

module.exports = router;