const prisma = require("../../config/database");

// Create an activity log
const createActivityLog = async (data, db = prisma) => {
  const {
    userId,
    action,
    description,
    entityType,
    entityId
  } = data;

  if (!userId || !action || !description) {
    throw new Error("Missing required activity log fields");
  }

  return await db.activityLog.create({
    data: {
      userId,
      action,
      description,
      entityType,
      entityId
    }
  });
};

// Get activity logs
const getActivityLogs = async (filters = {}) => {
  const {
    action,
    entityType,
    userId,
    page = 1,
    limit = 20
  } = filters;

  const currentPage = Math.max(Number(page) || 1, 1);
  const pageSize = Math.min(
    Math.max(Number(limit) || 20, 1),
    100
  );

  const skip = (currentPage - 1) * pageSize;

  const where = {
    ...(action && { action }),
    ...(entityType && { entityType }),
    ...(userId && { userId })
  };

  const [activities, total] = await Promise.all([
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

    prisma.activityLog.count({ where })
  ]);

  return {
    activities,
    pagination: {
      total,
      page: currentPage,
      limit: pageSize,
      totalPages: Math.ceil(total / pageSize)
    }
  };
};

module.exports = {
  createActivityLog,
  getActivityLogs
};