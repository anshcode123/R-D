require("dotenv").config();

const express = require("express");
const cors = require("cors");
const helmet = require("helmet");
const morgan = require("morgan");

const prisma = require("./config/database");

const categoryRoutes = require("./modules/inventory/category.routes");
const employeeRoutes = require("./modules/employees/employee.routes");
const authRoutes = require("./modules/auth/auth.routes");
const authenticate = require("./middleware/auth.middleware");
const errorHandler = require("./middleware/error.middleware");
const itemRoutes = require("./modules/inventory/item.routes");
const assignmentRoutes = require("./modules/assignments/assignment.routes");
const activityRoutes = require("./modules/activity/activity.routes");
const qrRoutes = require("./modules/qr/qr.routes");
const reportRoutes = require("./modules/reports/report.routes");

const app = express();

app.use(helmet());

app.use(cors({
    origin: process.env.CORS_ORIGIN || "http://localhost:3000"
}));

app.use(express.json());

app.use(morgan("dev"));

app.use("/api/reports", reportRoutes);
app.use("/api/qr", qrRoutes);
app.use("/api/employees", employeeRoutes);
app.use("/api/activity-logs", activityRoutes);
app.use("/api/categories", categoryRoutes);
app.use("/api/items", itemRoutes);
app.use("/api/assignments", assignmentRoutes);

app.get("/", (req, res) => {
    res.json({
        success: true,
        message: "R&D Inventory Management API is running"
    });
});

app.get("/api/health", async (req, res, next) => {
    try {
        await prisma.$queryRaw`SELECT 1`;

        res.json({
            success: true,
            server: "online",
            database: "connected"
        });
    } catch (error) {
        next(error);
    }
});

app.use("/api/auth", authRoutes);

app.get("/api/auth/me", authenticate, (req, res) => {
    res.json({
        success: true,
        data: req.user
    });
});

app.use(errorHandler);

const PORT = process.env.PORT || 3018;

app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
});