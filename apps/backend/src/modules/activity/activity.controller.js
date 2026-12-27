const activityService = require("./activity.service");

// Get all activity logs
const getActivityLogs = async (req, res, next) => {
  try {
    const {
      action,
      entityType,
      userId,
      page,
      limit
    } = req.query;

    const result = await activityService.getActivityLogs({
      action,
      entityType,
      userId,
      page,
      limit
    });

    return res.status(200).json({
      success: true,
      ...result
    });

  } catch (error) {
    next(error);
  }
};

module.exports = {
  getActivityLogs
};