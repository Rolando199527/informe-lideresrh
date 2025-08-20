const db = require('../lib/db');

module.exports = async (req, res) => {
  if (req.method !== 'GET') return res.status(405).json({ error: 'Method Not Allowed' });
  try {
    
    
    const { rows } = await db.query(`SELECT * FROM obtener_informes_desde(NULL, NULL)`);
    if (!rows || !rows.length) return res.status(404).json({ message: "Sin resultados" });
    return res.json({ message: "obtenerInforme ok", result: rows });
  } catch (err) {
    console.error("Error en obtenerInforme:", err);
    return res.status(500).json({ error: "Error interno" });
  }
};
