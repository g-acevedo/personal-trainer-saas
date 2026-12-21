import "dotenv/config";
import { prisma } from "../src/lib/prisma";

const plans = [
    {
        name: "Starter",
        slug: "starter",
        description: "Plan inicial para entrenadores personales.",
    },
    {
        name: "Pro",
        slug: "pro",
        description: "Plan intermedio para entrenadores personales.",
    },
    {
        name: "Premium",
        slug: "premium",
        description: "Plan avanzado para entrenadores personales.",
    },
];

async function main() {
    for (const plan of plans) {
        const result = await prisma.plan.upsert({
            where: { slug: plan.slug },
            update: {
                name: plan.name,
                description: plan.description,
                isActive: true,
            },
            create: {
                ...plan,
                isActive: true,
            },
        });

        console.log(`Seeded plan: ${result.name} (${result.slug})`);
    }

    console.log("Plan catalog seeded successfully.");
}

main()
    .catch((error) => {
        console.error("Seed failed:", error);
        process.exitCode = 1;
    })
    .finally(async () => {
        await prisma.$disconnect();
    });