const prisma = require("../../config/database");

// Create a new category
const createCategory = async (data) => {
  return await prisma.inventoryCategory.create({
    data: {
      name: data.name,
      description: data.description || null
    }
  });
};

// Get all categories
const getAllCategories = async () => {
  return await prisma.inventoryCategory.findMany({
    include: {
      _count: {
        select: { items: true }
      }
    },
    orderBy: {
      createdAt: "desc"
    }
  });
};

// Get category by ID
const getCategoryById = async (id) => {
  return await prisma.inventoryCategory.findUnique({
    where: { id },
    include: {
      items: true
    }
  });
};

// Update category
const updateCategory = async (id, data) => {
  return await prisma.inventoryCategory.update({
    where: { id },
    data: {
      name: data.name,
      description: data.description
    }
  });
};

// Delete category
const deleteCategory = async (id) => {
  return await prisma.inventoryCategory.delete({
    where: { id }
  });
};

module.exports = {
  createCategory,
  getAllCategories,
  getCategoryById,
  updateCategory,
  deleteCategory
};