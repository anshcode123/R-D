const assignmentService = require("./assignment.service");

// Assign item
const assignItem = async (req, res, next) => {
  try {
    const { employeeId, itemId, notes } = req.body;

    // Validate required fields
    if (!employeeId || !itemId) {
      return res.status(400).json({
        success: false,
        message: "Employee ID and Item ID are required"
      });
    }

    // Call service
    const assignment = await assignmentService.assignItem(
      {
        employeeId,
        itemId,
        notes
      },
      req.user.id
    );

    return res.status(201).json({
      success: true,
      message: "Inventory item assigned successfully",
      data: assignment
    });

  } catch (error) {

    const errors = {
      EMPLOYEE_NOT_FOUND: [404, "Employee not found"],
      EMPLOYEE_INACTIVE: [400, "Cannot assign items to an inactive employee"],
      ITEM_NOT_FOUND: [404, "Inventory item not found"],
      ITEM_NOT_AVAILABLE: [409, "Inventory item is not available for assignment"]
    };

    if (errors[error.message]) {
      const [status, message] = errors[error.message];

      return res.status(status).json({
        success: false,
        message
      });
    }

    next(error);
  }
};

// Return inventory item
const returnItem = async (req, res, next) => {
  try {
    const { notes } = req.body;

    const assignment = await assignmentService.returnItem(
      req.params.id,
      req.user.id,
      notes
    );

    return res.status(200).json({
      success: true,
      message: "Inventory item returned successfully",
      data: assignment
    });

  } catch (error) {

    const errors = {
      ASSIGNMENT_NOT_FOUND: [404, "Assignment not found"],
      ITEM_ALREADY_RETURNED: [409, "This item has already been returned"],
      ITEM_STATUS_INVALID: [409, "Item status is inconsistent with this assignment"]
    };

    if (errors[error.message]) {
      const [status, message] = errors[error.message];

      return res.status(status).json({
        success: false,
        message
      });
    }

    next(error);
  }
};

// Get all assignments
const getAllAssignments = async (req, res, next) => {
  try {
    const { employeeId, status } = req.query;

    const validStatuses = ["ACTIVE", "RETURNED"];

    if (status && !validStatuses.includes(status)) {
      return res.status(400).json({
        success: false,
        message: "Invalid assignment status"
      });
    }

    const assignments = await assignmentService.getAllAssignments({
      employeeId,
      status
    });

    res.status(200).json({
      success: true,
      count: assignments.length,
      data: assignments
    });

  } catch (error) {
    next(error);
  }
};


// Get assignment details
const getAssignmentById = async (req, res, next) => {
  try {
    const assignment = await assignmentService.getAssignmentById(
      req.params.id
    );

    if (!assignment) {
      return res.status(404).json({
        success: false,
        message: "Assignment not found"
      });
    }

    res.status(200).json({
      success: true,
      data: assignment
    });

  } catch (error) {
    next(error);
  }
};
module.exports = {
  assignItem,
  returnItem,
  getAllAssignments,
  getAssignmentById
};
