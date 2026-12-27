const reportService = require("./report.service");

// Check reports module
const getReportsStatus = async (req, res, next) => {
  try {
    const result = await reportService.getReportsModuleStatus();

    return res.status(200).json({
      success: true,
      data: result
    });

  } catch (error) {
    next(error);
  }
};

// Get inventory summary report
const getInventorySummary = async (req, res, next) => {
  try {
    const result = await reportService.getInventorySummary();

    return res.status(200).json({
      success: true,
      message: "Inventory summary retrieved successfully",
      data: result
    });

  } catch (error) {
    next(error);
  }
};

// Get assignment summary report
const getAssignmentSummary = async (req, res, next) => {
  try {
    const result = await reportService.getAssignmentSummary();

    return res.status(200).json({
      success: true,
      message: "Assignment summary retrieved successfully",
      data: result
    });

  } catch (error) {
    next(error);
  }
};

// Get employee-wise inventory report
const getEmployeeReports = async (req, res, next) => {
  try {
    const result = await reportService.getEmployeeReports();

    return res.status(200).json({
      success: true,
      message: "Employee reports retrieved successfully",
      data: result
    });

  } catch (error) {
    next(error);
  }
};


// Get activity report with filters
const getActivityReport = async (req, res, next) => {
  try {
    const {
      period,
      startDate,
      endDate,
      action,
      entityType,
      userId,
      page,
      limit
    } = req.query;

    const result = await reportService.getActivityReport({
      period,
      startDate,
      endDate,
      action,
      entityType,
      userId,
      page,
      limit
    });

    return res.status(200).json({
      success: true,
      message: "Activity report retrieved successfully",
      data: result
    });

  } catch (error) {

    const validationErrors = [
      "INVALID_PERIOD",
      "INVALID_DATE",
      "INVALID_DATE_RANGE",
      "BOTH_DATES_REQUIRED",
      "USE_PERIOD_OR_CUSTOM_DATES"
    ];

    if (validationErrors.includes(error.message)) {
      return res.status(400).json({
        success: false,
        message: error.message
      });
    }

    next(error);
  }
};

module.exports = {
  getReportsStatus,
  getInventorySummary,
  getAssignmentSummary,
  getEmployeeReports,
  getActivityReport
};