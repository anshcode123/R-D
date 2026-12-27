const qrService = require("./qr.service");

// Generate employee QR code
const generateEmployeeQRCode = async (req, res, next) => {
  try {
    const { employeeId } = req.params;

    // Generate identifier if it doesn't exist
    await qrService.generateEmployeeQR(employeeId);

    // Generate QR image
    const result = await qrService.generateQRCodeImage(employeeId);

    return res.status(201).json({
      success: true,
      message: "Employee QR code generated successfully",
      data: result
    });

  } catch (error) {
    if (error.message === "EMPLOYEE_NOT_FOUND") {
      return res.status(404).json({
        success: false,
        message: "Employee not found"
      });
    }

    next(error);
  }
};


// Get existing employee QR code
const getEmployeeQRCode = async (req, res, next) => {
  try {
    const { employeeId } = req.params;

    const result = await qrService.generateQRCodeImage(employeeId);

    return res.status(200).json({
      success: true,
      message: "Employee QR code retrieved successfully",
      data: result
    });

  } catch (error) {
    if (error.message === "QR_NOT_FOUND") {
      return res.status(404).json({
        success: false,
        message: "QR code not found for this employee"
      });
    }

    next(error);
  }
};

// Scan employee QR code
const scanEmployeeQRCode = async (req, res, next) => {
  try {
    const { token } = req.body;

    const result = await qrService.scanEmployeeQR(token);

    return res.status(200).json({
      success: true,
      message: "QR code scanned successfully",
      data: result
    });

  } catch (error) {
    if (error.message === "INVALID_QR_TOKEN") {
      return res.status(404).json({
        success: false,
        message: "Invalid or unrecognized QR code"
      });
    }

    if (error.message === "EMPLOYEE_INACTIVE") {
      return res.status(403).json({
        success: false,
        message: "This employee is inactive"
      });
    }

    next(error);
  }
};

module.exports = {
  generateEmployeeQRCode,
  getEmployeeQRCode,
  scanEmployeeQRCode
};