const employeeService = require("./employee.service");


// CREATE EMPLOYEE
const createEmployee = async (req, res, next) => {

    try {

        const { name, departmentId } = req.body;

        if (!name || !departmentId) {
            return res.status(400).json({
                success: false,
                message: "Name and department are required"
            });
        }

        const employee = await employeeService.createEmployee(req.body);

        res.status(201).json({
            success: true,
            message: "Employee created successfully",
            data: employee
        });

    } catch (error) {
        next(error);
    }
};


// GET ALL EMPLOYEES
const getAllEmployees = async (req, res, next) => {

    try {

        const employees = await employeeService.getAllEmployees(
            req.query.search
        );

        res.json({
            success: true,
            count: employees.length,
            data: employees
        });

    } catch (error) {
        next(error);
    }
};


// GET EMPLOYEE BY ID
const getEmployeeById = async (req, res, next) => {

    try {

        const employee = await employeeService.getEmployeeById(
            req.params.id
        );

        if (!employee) {
            return res.status(404).json({
                success: false,
                message: "Employee not found"
            });
        }

        res.json({
            success: true,
            data: employee
        });

    } catch (error) {
        next(error);
    }
};


// UPDATE EMPLOYEE
const updateEmployee = async (req, res, next) => {

    try {

        const employee = await employeeService.updateEmployee(
            req.params.id,
            req.body
        );

        res.json({
            success: true,
            message: "Employee updated successfully",
            data: employee
        });

    } catch (error) {
        next(error);
    }
};


// DEACTIVATE EMPLOYEE
const deactivateEmployee = async (req, res, next) => {

    try {

        const employee = await employeeService.deactivateEmployee(
            req.params.id
        );

        res.json({
            success: true,
            message: "Employee deactivated successfully",
            data: employee
        });

    } catch (error) {
        next(error);
    }
};

// Get employee inventory
const getEmployeeInventory = async (req, res, next) => {
  try {
    const inventory = await employeeService.getEmployeeInventory(
      req.params.id
    );

    if (!inventory) {
      return res.status(404).json({
        success: false,
        message: "Employee not found"
      });
    }

    res.status(200).json({
      success: true,
      data: inventory
    });

  } catch (error) {
    next(error);
  }
};

module.exports = {
    createEmployee,
    getAllEmployees,
    getEmployeeById,
    updateEmployee,
    deactivateEmployee,
    getEmployeeInventory
};