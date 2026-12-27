const prisma = require("../../config/database");

// Generate unique item code
const generateItemCode = async () => {
  const count = await prisma.inventoryItem.count();
  return `ITM-${String(count + 1).padStart(4, "0")}`;
};

// Create inventory item
const createItem = async (data) => {
  const itemCode = await generateItemCode();

  return await prisma.inventoryItem.create({
    data: {
      itemCode,
      name: data.name,
      description: data.description || null,
      serialNumber: data.serialNumber || null,
      brand: data.brand || null,
      model: data.model || null,
      location: data.location || null,
      categoryId: data.categoryId
    },
    include: {
      category: true
    }
  });
};

// Get all inventory items with search and filters
const getAllItems = async (search, status, categoryId) => {
  return await prisma.inventoryItem.findMany({
    where: {
      ...(search && {
        OR: [
          { name: { contains: search, mode: "insensitive" } },
          { itemCode: { contains: search, mode: "insensitive" } },
          { serialNumber: { contains: search, mode: "insensitive" } },
          { brand: { contains: search, mode: "insensitive" } }
        ]
      }),
      ...(status && { status }),
      ...(categoryId && { categoryId })
    },
    include: {
      category: true
    },
    orderBy: {
      createdAt: "desc"
    }
  });
};

// Get item by ID
const getItemById = async (id) => {
  return await prisma.inventoryItem.findUnique({
    where: { id },
    include: {
      category: true,
      assignments: {
        include: {
          employee: true,
          assignedBy: {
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
};

// Update item
const updateItem = async (id, data) => {
  return await prisma.inventoryItem.update({
    where: { id },
    data: {
      name: data.name,
      description: data.description,
      serialNumber: data.serialNumber,
      brand: data.brand,
      model: data.model,
      location: data.location,
      categoryId: data.categoryId
    },
    include: {
      category: true
    }
  });
};

// Update item status
const updateItemStatus = async (id, status) => {
  return await prisma.inventoryItem.update({
    where: { id },
    data: { status }
  });
};

// Get available inventory items
const getAvailableItems = async (filters = {}) => {
  const { search, categoryId, location } = filters;

  return await prisma.inventoryItem.findMany({
    where: {
      status: "AVAILABLE",

      ...(categoryId && {
        categoryId
      }),

      ...(location && {
        location: {
          contains: location,
          mode: "insensitive"
        }
      }),

      ...(search && {
        OR: [
          {
            name: {
              contains: search,
              mode: "insensitive"
            }
          },
          {
            itemCode: {
              contains: search,
              mode: "insensitive"
            }
          },
          {
            serialNumber: {
              contains: search,
              mode: "insensitive"
            }
          },
          {
            brand: {
              contains: search,
              mode: "insensitive"
            }
          }
        ]
      })
    },

    include: {
      category: true
    },

    orderBy: {
      createdAt: "desc"
    }
  });
};

module.exports = {
  createItem,
  getAllItems,
  getItemById,
  updateItem,
  updateItemStatus,
  getAvailableItems
};