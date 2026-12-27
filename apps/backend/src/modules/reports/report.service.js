const prisma = require("../../config/database");

// Get inventory summary report
const getInventorySummary = async () => {
  // Get total inventory count
  const totalItems = await prisma.inventoryItem.count();

  // Group inventory items by status
  const statusCounts = await prisma.inventoryItem.groupBy({
    by: ["status"],
    _count: {
      _all: true
    }
  });

  // Convert grouped results into an easy-to-use object
  const statusSummary = {
    AVAILABLE: 0,
    ASSIGNED: 0,
    MAINTENANCE: 0,
    LOST: 0,
    RETIRED: 0
  };

  statusCounts.forEach((item) => {
    statusSummary[item.status] = item._count._all;
  });

  // Calculate percentages
  const percentage = (count) => {
    if (totalItems === 0) return 0;

    return Number(((count / totalItems) * 100).toFixed(2));
  };

  return {
    totalItems,

    inventoryStatus: {
      available: {
        count: statusSummary.AVAILABLE,
        percentage: percentage(statusSummary.AVAILABLE)
      },

      assigned: {
        count: statusSummary.ASSIGNED,
        percentage: percentage(statusSummary.ASSIGNED)
      },

      maintenance: {
        count: statusSummary.MAINTENANCE,
        percentage: percentage(statusSummary.MAINTENANCE)
      },

      lost: {
        count: statusSummary.LOST,
        percentage: percentage(statusSummary.LOST)
      },

      retired: {
        count: statusSummary.RETIRED,
        percentage: percentage(statusSummary.RETIRED)
      }
    }
  };
};

// Get assignment summary report
const getAssignmentSummary = async () => {

  // Get total assignments
  const totalAssignments = await prisma.assignment.count();

  // Group assignments by status
  const statusCounts = await prisma.assignment.groupBy({
    by: ["status"],
    _count: {
      _all: true
    }
  });

  // Initialize status counts
  const statusSummary = {
    ACTIVE: 0,
    RETURNED: 0
  };

  statusCounts.forEach((item) => {
    statusSummary[item.status] = item._count._all;
  });

  // Count employees who have received at least one assignment
  const employeeAssignments = await prisma.assignment.groupBy({
    by: ["employeeId"]
  });

  const employeesWithAssignments = employeeAssignments.length;

  // Calculate percentages
  const percentage = (count) => {
    if (totalAssignments === 0) return 0;

    return Number(
      ((count / totalAssignments) * 100).toFixed(2)
    );
  };

  return {
    totalAssignments,

    employeesWithAssignments,

    assignmentStatus: {
      active: {
        count: statusSummary.ACTIVE,
        percentage: percentage(statusSummary.ACTIVE)
      },

      returned: {
        count: statusSummary.RETURNED,
        percentage: percentage(statusSummary.RETURNED)
      }
    }
  };
};

// Get employee-wise inventory report
const getEmployeeReports = async () => {

  // Fetch employees with their departments and assignment history
  const employees = await prisma.employee.findMany({
    include: {
      department: {
        select: {
          id: true,
          name: true
        }
      },
      assignments: {
        include: {
          item: {
            select: {
              id: true,
              itemCode: true,
              name: true,
              status: true
            }
          }
        },
        orderBy: {
          assignedAt: "desc"
        }
      }
    },
    orderBy: {
      name: "asc"
    }
  });

  // Prepare department-wise statistics
  const departmentSummary = {};

  // Prepare employee reports
  const employeeReports = employees.map((employee) => {

    const totalAssignments = employee.assignments.length;

    const activeAssignments = employee.assignments.filter(
      (assignment) => assignment.status === "ACTIVE"
    );

    const returnedAssignments = employee.assignments.filter(
      (assignment) => assignment.status === "RETURNED"
    );

    const departmentName = employee.department?.name || "Unassigned";

    // Initialize department summary
    if (!departmentSummary[departmentName]) {
      departmentSummary[departmentName] = {
        department: departmentName,
        totalEmployees: 0,
        totalAssignments: 0,
        currentlyAssigned: 0,
        returned: 0
      };
    }

    // Update department statistics
    departmentSummary[departmentName].totalEmployees += 1;
    departmentSummary[departmentName].totalAssignments += totalAssignments;
    departmentSummary[departmentName].currentlyAssigned += activeAssignments.length;
    departmentSummary[departmentName].returned += returnedAssignments.length;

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
        totalAssignments,
        currentlyAssigned: activeAssignments.length,
        returned: returnedAssignments.length
      },

      currentInventory: activeAssignments.map(
        (assignment) => ({
          assignmentId: assignment.id,
          assignedAt: assignment.assignedAt,
          item: assignment.item
        })
      ),

      assignmentHistory: employee.assignments
    };
  });

  return {
    totalEmployees: employees.length,

    employeesWithInventory: employeeReports.filter(
      (report) => report.summary.currentlyAssigned > 0
    ).length,

    employeeReports,

    departmentSummary: Object.values(departmentSummary)
  };
};

// Get activity report with filters and pagination
const getActivityReport = async (filters = {}) => {
  const {
    period,
    startDate,
    endDate,
    action,
    entityType,
    userId,
    page = 1,
    limit = 20
  } = filters;

  // Validate pagination
  const currentPage = Math.max(Number(page) || 1, 1);
  const pageSize = Math.min(Math.max(Number(limit) || 20, 1), 100);

  const skip = (currentPage - 1) * pageSize;

  // Build database filters
  const where = {
    ...(action && { action }),
    ...(entityType && { entityType }),
    ...(userId && { userId })
  };

  // Date filtering
  let dateStart;
  let dateEnd;

  const now = new Date();

  if (period) {
    if (startDate || endDate) {
      throw new Error("USE_PERIOD_OR_CUSTOM_DATES");
    }

    dateEnd = now;

    if (period === "today") {
      dateStart = new Date(now);
      dateStart.setUTCHours(0, 0, 0, 0);
    } 
    
    else if (period === "last7days") {
      dateStart = new Date(now);
      dateStart.setUTCDate(dateStart.getUTCDate() - 7);
    } 
    
    else if (period === "last30days") {
      dateStart = new Date(now);
      dateStart.setUTCDate(dateStart.getUTCDate() - 30);
    } 
    
    else {
      throw new Error("INVALID_PERIOD");
    }
  } 
  
  else if (startDate || endDate) {

    if (!startDate || !endDate) {
      throw new Error("BOTH_DATES_REQUIRED");
    }

    dateStart = new Date(startDate);
    dateEnd = new Date(endDate);

    if (
      Number.isNaN(dateStart.getTime()) ||
      Number.isNaN(dateEnd.getTime())
    ) {
      throw new Error("INVALID_DATE");
    }

    // Include the entire end date when YYYY-MM-DD is supplied
    if (/^\d{4}-\d{2}-\d{2}$/.test(endDate)) {
      dateEnd.setUTCHours(23, 59, 59, 999);
    }

    if (dateStart > dateEnd) {
      throw new Error("INVALID_DATE_RANGE");
    }
  }

  if (dateStart && dateEnd) {
    where.createdAt = {
      gte: dateStart,
      lte: dateEnd
    };
  }

  // Fetch activities and statistics
  const [activities, totalActivities, actionCounts] =
    await Promise.all([

      prisma.activityLog.findMany({
        where,
        include: {
          user: {
            select: {
              id: true,
              name: true,
              email: true,
              role: true
            }
          }
        },
        orderBy: {
          createdAt: "desc"
        },
        skip,
        take: pageSize
      }),

      prisma.activityLog.count({
        where
      }),

      prisma.activityLog.groupBy({
        by: ["action"],
        where,
        _count: {
          _all: true
        }
      })

    ]);

  // Prepare action summary
  const activitySummary = {};

  actionCounts.forEach((activity) => {
    activitySummary[activity.action] = activity._count._all;
  });

  return {
    totalActivities,
    displayedActivities: activities.length,

    activitySummary,

    pagination: {
      total: totalActivities,
      page: currentPage,
      limit: pageSize,
      totalPages: Math.ceil(totalActivities / pageSize)
    },

    filters: {
      period: period || null,
      startDate: dateStart || null,
      endDate: dateEnd || null,
      action: action || null,
      entityType: entityType || null,
      userId: userId || null
    },

    activities
  };
};

module.exports = {
  getReportsModuleStatus: async () => ({
    module: "Reports",
    status: "Active",
    message: "Reports module is working successfully"
  }),

  getInventorySummary,
  getAssignmentSummary,
  getEmployeeReports,
  getActivityReport
};