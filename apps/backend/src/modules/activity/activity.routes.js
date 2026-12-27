const express = require("express");

const router = express.Router();

const activityController = require("./activity.controller");

const authenticate = require("../../middleware/auth.middleware");
const authorize = require("../../middleware/role.middleware");

router.use(authenticate);

// Only administrators and inventory managers can view activity logs
router.get(
  "/",
  authorize("ADMIN", "INVENTORY_MANAGER"),
  activityController.getActivityLogs
);

module.exports = router;