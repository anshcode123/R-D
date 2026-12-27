const express = require("express");
const router = express.Router();

const assignmentController = require("./assignment.controller");

const authenticate = require("../../middleware/auth.middleware");
const authorize = require("../../middleware/role.middleware");

router.use(authenticate);

// Assign inventory
router.post(
  "/",
  authorize("ADMIN", "INVENTORY_MANAGER"),
  assignmentController.assignItem
);

// Get all assignments
router.get(
  "/",
  assignmentController.getAllAssignments
);

// Get assignment details
router.get(
  "/:id",
  assignmentController.getAssignmentById
);

// Return inventory
router.patch(
  "/:id/return",
  authorize("ADMIN", "INVENTORY_MANAGER"),
  assignmentController.returnItem
);

module.exports = router;