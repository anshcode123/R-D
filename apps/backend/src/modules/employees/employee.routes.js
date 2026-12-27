const express = require("express");

const router = express.Router();

const employeeController = require("./employee.controller");

const authenticate = require("../../middleware/auth.middleware");

const authorize = require("../../middleware/role.middleware");


// CREATE EMPLOYEE
router.post(
    "/",
    authenticate,
    authorize("ADMIN", "INVENTORY_MANAGER"),
    employeeController.createEmployee
);


// GET ALL EMPLOYEES
router.get(
    "/",
    authenticate,
    employeeController.getAllEmployees
);


// GET EMPLOYEE BY ID
router.get(
    "/:id",
    authenticate,
    employeeController.getEmployeeById
);


// UPDATE EMPLOYEE
router.put(
    "/:id",
    authenticate,
    authorize("ADMIN", "INVENTORY_MANAGER"),
    employeeController.updateEmployee
);


// DEACTIVATE EMPLOYEE
router.patch(
    "/:id/deactivate",
    authenticate,
    authorize("ADMIN"),
    employeeController.deactivateEmployee
);

router.get(
  "/:id/inventory",
  authenticate,
  employeeController.getEmployeeInventory
);

module.exports = router;