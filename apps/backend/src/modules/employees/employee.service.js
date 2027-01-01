const prisma = require("../../config/database");

const getOrCreateResearchDepartment = async (tx = prisma) => {
    return await tx.department.upsert({
        where: { name: "R&D" },
        update: {},
        create: {
            name: "R&D",
            description: "Research and Development"
        }
    });
};

const generateEmployeeCode = async () => {
    const count = await prisma.employee.count();

    const nextNumber = count + 1;

    return `EMP-${String(nextNumber).padStart(4, "0")}`;
};


// CREATE EMPLOYEE
const createEmployee = async (data) => {

    const employeeCode = await generateEmployeeCode();
    const department = await getOrCreateResearchDepartment();

    const employee = await prisma.employee.create({
        data: {
            employeeCode,
            name: data.name,
            email: data.email || null,
            phone: data.phone || null,
            designation: data.designation || null,
            departmentId: department.id
        },
        include: {
            department: true
        }
    });

    return employee;
};


// GET ALL EMPLOYEES
const getAllEmployees = async (search) => {

    return await prisma.employee.findMany({

        where: {
            status: "ACTIVE",

            ...(search && {
                OR: [
                    {
                        name: {
                            contains: search,
                            mode: "insensitive"
                        }
                    },
                    {
                        employeeCode: {
                            contains: search,
                            mode: "insensitive"
                        }
                    }
                ]
            })
        },

        include: {
            department: true
        },

        orderBy: {
            createdAt: "desc"
        }
    });
};


// GET EMPLOYEE BY ID
const getEmployeeById = async (id) => {

    return await prisma.employee.findUnique({

        where: { id },

        include: {
            department: true,

            assignments: {
                where: {
                    status: "ACTIVE"
                },

                include: {
                    item: {
                        include: {
                            category: true
                        }
                    }
                }
            }
        }
    });
};


// UPDATE EMPLOYEE
const updateEmployee = async (id, data) => {

    return await prisma.employee.update({

        where: { id },

        data: {
            name: data.name,
            email: data.email,
            phone: data.phone,
            designation: data.designation,
            departmentId: data.departmentId
        },

        include: {
            department: true
        }
    });
};


// DEACTIVATE EMPLOYEE
const deactivateEmployee = async (id) => {

    return await prisma.employee.update({

        where: { id },

        data: {
            status: "INACTIVE"
        }
    });
};

// Get employee inventory and assignment history
const getEmployeeInventory = async (employeeId) => {

  const employee = await prisma.employee.findUnique({
    where: {
      id: employeeId
    },
    include: {
      department: true,
      assignments: {
        include: {
          item: {
            include: {
              category: true
            }
          },
          assignedBy: {
            select: {
              id: true,
              name: true,
              email: true
            }
          },
          returnedBy: {
            select: {
              id: true,
              name: true,
              email: true
            }
          }
        },
        orderBy: {
          assignedAt: "desc"
        }
      }
    }
  });

  if (!employee) {
    return null;
  }

  const activeItems = employee.assignments.filter(
    assignment => assignment.status === "ACTIVE"
  );

  const returnedItems = employee.assignments.filter(
    assignment => assignment.status === "RETURNED"
  );

  return {
    employee: {
      id: employee.id,
      employeeCode: employee.employeeCode,
      name: employee.name,
      email: employee.email,
      designation: employee.designation,
      status: employee.status,
      department: employee.department
    },
    summary: {
      totalAssignments: employee.assignments.length,
      currentlyAssigned: activeItems.length,
      returned: returnedItems.length
    },
    currentInventory: activeItems,
    assignmentHistory: employee.assignments
  };
};

// Scan employee QR code and retrieve inventory
const scanEmployeeQR = async (token) => {
  if (!token || typeof token !== "string") {
    throw new Error("INVALID_QR_TOKEN");
  }

  // Find QR identifier using scanned token
  const qrIdentifier = await prisma.qRIdentifier.findUnique({
    where: { token },
    select: {
      employeeId: true
    }
  });

  if (!qrIdentifier) {
    throw new Error("INVALID_QR_TOKEN");
  }

  // Retrieve employee details and inventory
  const inventory = await employeeService.getEmployeeInventory(
    qrIdentifier.employeeId
  );

  return inventory;
};

module.exports = {
    createEmployee,
    getAllEmployees,
    getEmployeeById,
    updateEmployee,
    deactivateEmployee,
    getEmployeeInventory,
    scanEmployeeQR
};