const crypto = require("crypto");
const prisma = require("../../config/database");
const QRCode = require("qrcode");
const employeeService = require("../employees/employee.service");
const {
  createEmployeeQrUrl,
  employeeQrBaseUrl
} = require("../../config/app.config");

// Generate unique employee QR identifier
const generateEmployeeQR = async (employeeId) => {

  // 1. Check employee exists
  const employee = await prisma.employee.findUnique({
    where: {
      id: employeeId
    }
  });

  if (!employee) {
    throw new Error("EMPLOYEE_NOT_FOUND");
  }

  // 2. Check whether QR identifier already exists
  const existingQR = await prisma.qRIdentifier.findUnique({
    where: {
      employeeId
    }
  });

  if (existingQR) {
    return existingQR;
  }

  // 3. Generate secure random token
  const token = crypto.randomBytes(32).toString("hex");

  // 4. Store QR identifier
  const qrIdentifier = await prisma.qRIdentifier.create({
    data: {
      token,
      employeeId
    }
  });

  return qrIdentifier;
};


// Get employee QR identifier
const getEmployeeQR = async (employeeId) => {

  const qrIdentifier = await prisma.qRIdentifier.findUnique({
    where: {
      employeeId
    }
  });

  if (!qrIdentifier) {
    throw new Error("QR_NOT_FOUND");
  }

  return qrIdentifier;
};

// Generate employee QR code image
const generateQRCodeImage = async (employeeId) => {

  // 1. Get employee QR identifier
  const qrIdentifier = await getEmployeeQR(employeeId);
  const employee = await prisma.employee.findUnique({
    where: { id: employeeId },
    select: { employeeCode: true }
  });

  if (!employee) {
    throw new Error("EMPLOYEE_NOT_FOUND");
  }

  // 2. Generate QR code image
  const qrImage = await QRCode.toDataURL(
    createEmployeeQrUrl(employee.employeeCode),
    {
      errorCorrectionLevel: "H",
      type: "image/png",
      width: 400,
      margin: 2,
      color: {
        dark: "#000000",
        light: "#FFFFFF"
      }
    }
  );

  // 3. Return QR image
  return {
    employeeId,
    qrImage
  };
};

// Scan employee QR code
const scanEmployeeQR = async (token) => {
  if (typeof token !== "string" || !token) {
    throw new Error("INVALID_QR_TOKEN");
  }

  let employee;

  if (/^[a-f0-9]{64}$/i.test(token)) {
    const qrIdentifier = await prisma.qRIdentifier.findUnique({
      where: { token },
      include: {
        employee: {
          include: {
            department: true
          }
        }
      }
    });

    employee = qrIdentifier?.employee;
  } else {
    const employeeCode = parseEmployeeQrUrl(token);
    if (employeeCode) {
      employee = await prisma.employee.findUnique({
        where: { employeeCode },
        include: { department: true }
      });
    }
  }

  if (!employee) {
    throw new Error("INVALID_QR_TOKEN");
  }

  // Block inactive employees
  if (employee.status !== "ACTIVE") {
    throw new Error("EMPLOYEE_INACTIVE");
  }

  // Retrieve employee inventory
  const inventory = await employeeService.getEmployeeInventory(
    employee.id
  );

  return inventory;
};

const parseEmployeeQrUrl = (value) => {
  let scannedUrl;
  let baseUrl;

  try {
    scannedUrl = new URL(value);
    baseUrl = new URL(employeeQrBaseUrl);
  } catch {
    return null;
  }

  const employeePathPrefix =
    `${baseUrl.pathname.replace(/\/+$/, "")}/employee/`;
  if (
    scannedUrl.origin !== baseUrl.origin ||
    !scannedUrl.pathname.startsWith(employeePathPrefix) ||
    scannedUrl.search ||
    scannedUrl.hash
  ) {
    return null;
  }

  const encodedEmployeeCode =
    scannedUrl.pathname.slice(employeePathPrefix.length);
  if (!encodedEmployeeCode || encodedEmployeeCode.includes("/")) {
    return null;
  }

  try {
    return decodeURIComponent(encodedEmployeeCode);
  } catch {
    return null;
  }
};

module.exports = {
  generateEmployeeQR,
  getEmployeeQR,
  generateQRCodeImage,
  scanEmployeeQR
};