const itemService = require("./item.service");

const validStatuses = [
  "AVAILABLE",
  "ASSIGNED",
  "MAINTENANCE",
  "RETIRED",
  "LOST"
];

// Create item
const createItem = async (req, res, next) => {
  try {
    const { name, categoryId } = req.body;

    if (!name || !name.trim() || !categoryId) {
      return res.status(400).json({
        success: false,
        message: "Item name and category are required"
      });
    }

    const item = await itemService.createItem(req.body);

    res.status(201).json({
      success: true,
      message: "Inventory item created successfully",
      data: item
    });
  } catch (error) {
    next(error);
  }
};

// Get all items
const getAllItems = async (req, res, next) => {
  try {
    const { search, status, categoryId } = req.query;

    if (status && !validStatuses.includes(status)) {
      return res.status(400).json({
        success: false,
        message: "Invalid inventory status"
      });
    }

    const items = await itemService.getAllItems(
      search,
      status,
      categoryId
    );

    res.status(200).json({
      success: true,
      data: items
    });
  } catch (error) {
    next(error);
  }
};

// Get item by ID
const getItemById = async (req, res, next) => {
  try {
    const item = await itemService.getItemById(req.params.id);

    if (!item) {
      return res.status(404).json({
        success: false,
        message: "Inventory item not found"
      });
    }

    res.status(200).json({
      success: true,
      data: item
    });
  } catch (error) {
    next(error);
  }
};

// Update item
const updateItem = async (req, res, next) => {
  try {
    const item = await itemService.updateItem(
      req.params.id,
      req.body
    );

    res.status(200).json({
      success: true,
      message: "Inventory item updated successfully",
      data: item
    });
  } catch (error) {
    next(error);
  }
};

// Update status
const updateItemStatus = async (req, res, next) => {
  try {
    const { status } = req.body;

    if (!validStatuses.includes(status)) {
      return res.status(400).json({
        success: false,
        message: "Invalid inventory status"
      });
    }

    const item = await itemService.updateItemStatus(
      req.params.id,
      status
    );

    res.status(200).json({
      success: true,
      message: "Inventory status updated successfully",
      data: item
    });
  } catch (error) {
    next(error);
  }
};

// Get available inventory items
const getAvailableItems = async (req, res, next) => {
  try {
    const { search, categoryId, location } = req.query;

    const items = await itemService.getAvailableItems({
      search,
      categoryId,
      location
    });

    return res.status(200).json({
      success: true,
      count: items.length,
      data: items
    });

  } catch (error) {
    next(error);
  }
};

module.exports = {
  createItem,
  getAllItems,
  getItemById,
  updateItem,
  updateItemStatus,
  getAvailableItems
};