const prisma = require("../../config/database");
const activityService = require("../activity/activity.service");

// Assign inventory item to employee
const assignItem = async (data, assignedById) => {
  return await prisma.$transaction(async (tx) => {

    // 1. Check employee
    const employee = await tx.employee.findUnique({
      where: {
        id: data.employeeId
      }
    });

    if (!employee) {
      throw new Error("EMPLOYEE_NOT_FOUND");
    }

    if (employee.status !== "ACTIVE") {
      throw new Error("EMPLOYEE_INACTIVE");
    }

    // 2. Check item exists
    const item = await tx.inventoryItem.findUnique({
      where: {
        id: data.itemId
      }
    });

    if (!item) {
      throw new Error("ITEM_NOT_FOUND");
    }

    // 3. Atomically change AVAILABLE to ASSIGNED
    const updatedItem = await tx.inventoryItem.updateMany({
      where: {
        id: data.itemId,
        status: "AVAILABLE"
      },
      data: {
        status: "ASSIGNED"
      }
    });

    if (updatedItem.count === 0) {
      throw new Error("ITEM_NOT_AVAILABLE");
    }

    // 4. Create assignment record
    const assignment = await tx.assignment.create({
      data: {
        employeeId: data.employeeId,
        itemId: data.itemId,
        assignedById,
        notes: data.notes
      },
      include: {
        employee: true,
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
        }
      }
    });

    // 5. Create activity log
    await activityService.createActivityLog(
      {
        userId: assignedById,
        action: "ITEM_ASSIGNED",
        description: `${assignment.item.name} assigned to ${assignment.employee.name}`,
        entityType: "ASSIGNMENT",
        entityId: assignment.id
      },
      tx
    );

    return assignment;
  });
};


// Return inventory item
const returnItem = async (assignmentId, returnedById, notes) => {
  return await prisma.$transaction(async (tx) => {

    // 1. Find active assignment
    const assignment = await tx.assignment.findUnique({
      where: {
        id: assignmentId
      },
      include: {
        item: true,
        employee: true
      }
    });

    if (!assignment) {
      throw new Error("ASSIGNMENT_NOT_FOUND");
    }

    if (assignment.status !== "ACTIVE") {
      throw new Error("ITEM_ALREADY_RETURNED");
    }

    // 2. Change item status to AVAILABLE
    const updatedItem = await tx.inventoryItem.updateMany({
      where: {
        id: assignment.itemId,
        status: "ASSIGNED"
      },
      data: {
        status: "AVAILABLE"
      }
    });

    if (updatedItem.count === 0) {
      throw new Error("ITEM_STATUS_INVALID");
    }

    // 3. Update assignment record
    const returnedAssignment = await tx.assignment.update({
      where: {
        id: assignmentId
      },
      data: {
        status: "RETURNED",
        returnedAt: new Date(),
        returnedById,
        ...(notes !== undefined && {
          notes: notes
        })
      },
      include: {
        employee: true,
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
      }
    });

    // 4. Create activity log
    await activityService.createActivityLog(
      {
        userId: returnedById,
        action: "ITEM_RETURNED",
        description: `${returnedAssignment.item.name} returned by ${returnedAssignment.employee.name}`,
        entityType: "ASSIGNMENT",
        entityId: returnedAssignment.id
      },
      tx
    );

    return returnedAssignment;
  });
};


// Get all assignments with optional filters
const getAllAssignments = async (filters = {}) => {
  const { employeeId, status } = filters;

  return await prisma.assignment.findMany({
    where: {
      ...(employeeId && { employeeId }),
      ...(status && { status })
    },
    include: {
      employee: {
        include: {
          department: true
        }
      },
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
  });
};


// Get assignment details by ID
const getAssignmentById = async (id) => {
  return await prisma.assignment.findUnique({
    where: { id },
    include: {
      employee: {
        include: {
          department: true
        }
      },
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
    }
  });
};


module.exports = {
  assignItem,
  returnItem,
  getAllAssignments,
  getAssignmentById
};