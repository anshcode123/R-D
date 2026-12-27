const express = require("express");
const router = express.Router();

const categoryController = require("./category.controller");

const authenticate = require("../../middleware/auth.middleware");
const authorize = require("../../middleware/role.middleware");

router.use(authenticate);

router.post(
  "/",
  authorize("ADMIN", "INVENTORY_MANAGER"),
  categoryController.createCategory
);

router.get("/", categoryController.getAllCategories);

router.get("/:id", categoryController.getCategoryById);

router.put(
  "/:id",
  authorize("ADMIN", "INVENTORY_MANAGER"),
  categoryController.updateCategory
);

router.delete(
  "/:id",
  authorize("ADMIN"),
  categoryController.deleteCategory
);

module.exports = router;