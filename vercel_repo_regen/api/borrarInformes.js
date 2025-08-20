const db = require('../lib/db');

module.exports = async (req, res) => {
  if (req.method !== 'DELETE') return res.status(405).json({ error: 'Method Not Allowed' });
  try {
    const result = await db.query("DELETE FROM informes RETURNING *;");
    res.status(200).json({ message: "Informes borrados correctamente", count: result.rowCount });
  } catch (err) {
    console.error("Error en borrarInformes:", err);
    res.status(500).json({ error: "Error al borrar informes" });
  }
};
