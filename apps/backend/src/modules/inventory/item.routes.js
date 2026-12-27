const express = require("express");
const router = express.Router();

const itemController = require("./item.controller");

const authenticate = require("../../middleware/auth.middleware");
const authorize = require("../../middleware/role.middleware");

router.use(authenticate);

router.post(
  "/",
  authorize("ADMIN", "INVENTORY_MANAGER"),
  itemController.createItem
);

router.get("/", itemController.getAllItems);

router.get(
  "/available",
  itemController.getAvailableItems
);

router.get("/:id", itemController.getItemById);

router.put(
  "/:id",
  authorize("ADMIN", "INVENTORY_MANAGER"),
  itemController.updateItem
);

router.patch(
  "/:id/status",
  authorize("ADMIN", "INVENTORY_MANAGER"),
  itemController.updateItemStatus
);

module.exports = router;