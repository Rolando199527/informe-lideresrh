const db = require('../lib/db');

module.exports = async (req, res) => {
  if (req.method !== 'POST') return res.status(405).json({ error: 'Method Not Allowed' });
  try {
    const {
      lideres,
      diaconoCoordinador,
      fecha,
      asistencia = {},  // miercoles, viernes, sabado, domingo, santa_cena, doulos, contactado
      redDiscipulos,
      nuevosDiscipulos,
      ofrenda,
      nombreNuevosDiscipulos,
      totales = {}      // total_miercoles, total_viernes, total_sabado, total_domingo
    } = req.body || {};

    const {
      miercoles = 0, viernes = 0, sabado = 0, domingo = 0,
      santa_cena = 0, doulos = 0, contactado = 0,
    } = asistencia;

    const {
      total_miercoles = miercoles, total_viernes = viernes, total_sabado = sabado, total_domingo = domingo
    } = totales;

    const nombres = Array.isArray(nombreNuevosDiscipulos)
      ? nombreNuevosDiscipulos.filter(n => (n || '').trim() !== '')
      : [];

    const values = [
      Number(lideres),
      diaconoCoordinador || null,
      fecha || new Date(),
      Number(miercoles)||0, Number(viernes)||0, Number(sabado)||0, Number(domingo)||0,
      Number(santa_cena)||0, Number(doulos)||0, Number(contactado)||0,
      Number(redDiscipulos)||0, Number(nuevosDiscipulos)||0, Number(ofrenda)||0,
      nombres,
      Number(total_miercoles)||0, Number(total_viernes)||0, Number(total_sabado)||0, Number(total_domingo)||0
    ];

    const { rows } = await db.query(`INSERT INTO informes (
        lider_id, diacono_coordinador, fecha,
        asistencia_miercoles, asistencia_viernes, asistencia_sabado, asistencia_domingo,
        asistencia_santa_cena, asistencia_doulos, contactado,
        red_discipulos, nuevos_discipulos, ofrenda, nombre_nuevos_discipulos,
        total_miercoles, total_viernes, total_sabado, total_domingo
      )
      VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18)
      RETURNING *;`, values);
    return res.status(200).json({ message: "Informe guardado exitosamente", result: rows[0] });
  } catch (err) {
    console.error("Error en guardarInforme:", err);
    return res.status(500).json({ error: "Error al guardar datos de informes" });
  }
};
