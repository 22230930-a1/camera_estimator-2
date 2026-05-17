const express = require("express");
const cors = require("cors");
const { Pool } = require("pg");
require("dotenv").config();

const app = express();

// Strong CORS fix for Flutter Web / Chrome
app.use(
  cors({
    origin: "*",
    methods: ["GET", "POST", "PUT", "DELETE", "OPTIONS"],
    allowedHeaders: ["Content-Type", "Authorization"],
  })
);

app.use(express.json());

// Supabase PostgreSQL connection
const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  ssl: {
    rejectUnauthorized: false,
  },
});

// Test route
app.get("/", (req, res) => {
  res.json({
    message: "Camera Estimator API is running",
  });
});

// READ all estimates
app.get("/api/estimates", async (req, res) => {
  try {
    const result = await pool.query(
      "SELECT * FROM estimates ORDER BY created_at DESC"
    );

    res.json(result.rows);
  } catch (error) {
    console.error("Error fetching estimates:", error.message);
    res.status(500).json({
      message: "Error fetching estimates",
      error: error.message,
    });
  }
});

// READ one estimate
app.get("/api/estimates/:id", async (req, res) => {
  try {
    const result = await pool.query("SELECT * FROM estimates WHERE id = $1", [
      req.params.id,
    ]);

    if (result.rows.length === 0) {
      return res.status(404).json({
        message: "Estimate not found",
      });
    }

    res.json(result.rows[0]);
  } catch (error) {
    console.error("Error fetching estimate:", error.message);
    res.status(500).json({
      message: "Error fetching estimate",
      error: error.message,
    });
  }
});

// CREATE estimate
app.post("/api/estimates", async (req, res) => {
  try {
    const {
      customer_name,
      phone,
      camera_type,
      camera_count,
      nvr_type,
      installation_type,
      cable_meters,
      total_price,
      notes,
    } = req.body;

    if (!customer_name || !phone || !camera_type || !camera_count || !nvr_type) {
      return res.status(400).json({
        message: "Please fill all required fields",
      });
    }

    const result = await pool.query(
      `INSERT INTO estimates
      (customer_name, phone, camera_type, camera_count, nvr_type, installation_type, cable_meters, total_price, notes)
      VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9)
      RETURNING *`,
      [
        customer_name,
        phone,
        camera_type,
        Number(camera_count),
        nvr_type,
        installation_type || "",
        Number(cable_meters) || 0,
        Number(total_price) || 0,
        notes || "",
      ]
    );

    res.status(201).json({
      message: "Estimate created successfully",
      estimate: result.rows[0],
    });
  } catch (error) {
    console.error("Error creating estimate:", error.message);
    res.status(500).json({
      message: "Error creating estimate",
      error: error.message,
    });
  }
});

// UPDATE estimate
app.put("/api/estimates/:id", async (req, res) => {
  try {
    const {
      customer_name,
      phone,
      camera_type,
      camera_count,
      nvr_type,
      installation_type,
      cable_meters,
      total_price,
      notes,
    } = req.body;

    const result = await pool.query(
      `UPDATE estimates SET
      customer_name = $1,
      phone = $2,
      camera_type = $3,
      camera_count = $4,
      nvr_type = $5,
      installation_type = $6,
      cable_meters = $7,
      total_price = $8,
      notes = $9
      WHERE id = $10
      RETURNING *`,
      [
        customer_name,
        phone,
        camera_type,
        Number(camera_count),
        nvr_type,
        installation_type || "",
        Number(cable_meters) || 0,
        Number(total_price) || 0,
        notes || "",
        req.params.id,
      ]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        message: "Estimate not found",
      });
    }

    res.json({
      message: "Estimate updated successfully",
      estimate: result.rows[0],
    });
  } catch (error) {
    console.error("Error updating estimate:", error.message);
    res.status(500).json({
      message: "Error updating estimate",
      error: error.message,
    });
  }
});

// DELETE estimate
app.delete("/api/estimates/:id", async (req, res) => {
  try {
    const result = await pool.query(
      "DELETE FROM estimates WHERE id = $1 RETURNING *",
      [req.params.id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        message: "Estimate not found",
      });
    }

    res.json({
      message: "Estimate deleted successfully",
    });
  } catch (error) {
    console.error("Error deleting estimate:", error.message);
    res.status(500).json({
      message: "Error deleting estimate",
      error: error.message,
    });
  }
});

const PORT = process.env.PORT || 5000;

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});