const employeeQrBaseUrl = (
    process.env.EMPLOYEE_QR_BASE_URL || "https://example.com"
).replace(/\/+$/, "");

const createEmployeeQrUrl = (employeeCode) =>
    `${employeeQrBaseUrl}/employee/${encodeURIComponent(employeeCode)}`;

module.exports = {
    employeeQrBaseUrl,
    createEmployeeQrUrl
};
