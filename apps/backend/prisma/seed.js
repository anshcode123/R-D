require("dotenv").config();

const { PrismaClient } = require("@prisma/client");
const bcrypt = require("bcryptjs");

const prisma = new PrismaClient();

async function main() {
    const email = process.env.ADMIN_EMAIL?.trim().toLowerCase();
    const password = process.env.ADMIN_PASSWORD;
    const name = process.env.ADMIN_NAME;

    if (!email || !password || !name) {
        throw new Error("Admin environment variables are required");
    }

    if (password.length < 8) {
        throw new Error("Admin password must be at least 8 characters");
    }

    await prisma.department.upsert({
        where: { name: "R&D" },
        update: {},
        create: {
            name: "R&D",
            description: "Research and Development"
        }
    });

    const existingAdmin = await prisma.user.findUnique({
        where: { email }
    });

    if (existingAdmin) {
        console.log("Admin already exists");
        return;
    }

    const hashedPassword = await bcrypt.hash(password, 12);

    await prisma.user.create({
        data: {
            name,
            email,
            password: hashedPassword,
            role: "ADMIN"
        }
    });

    console.log("Initial administrator created successfully");
}

main()
    .catch(console.error)
    .finally(async () => {
        await prisma.$disconnect();
    });