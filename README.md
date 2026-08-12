#  RetailChain — Consolidación de Inventario con UNION y UNION ALL

Este documento analiza los resultados técnicos de la unificación del inventario de dos sucursales (Norte y Sur) mediante los operadores de conjuntos **`UNION`** y **`UNION ALL`**.

---

## 1. Conteo de Filas e Interpretación de Resultados

* **`UNION ALL` (Consulta de Auditoría):** Devuelve **14 filas**.
  * *Explicación:* Conserva absolutamente todas las filas de la Sucursal Norte (7 filas) y de la Sucursal Sur (7 filas), dando un total de $7 + 7 = 14$ registros transaccionales.
* **`UNION` (Consulta de Catálogo Unificado):** Devuelve **8 filas** (seleccionando `id_producto`, `nombre_producto` y `categoria`).
  * *Explicación:* Al seleccionar las columnas maestras del catálogo, `UNION` elimina las filas idénticas.

###  ¿Qué registros se eliminaron en `UNION` y por qué?
Los productos con IDs `103`, `104` y `106` existen en ambas sucursales con la misma clave y descripción:
* `(103, 'Monitor 4K 27"', 'Computación')`
* `(104, 'Teclado Mecánico', 'Accesorios')`
* `(106, 'SSD Externo 1TB', 'Almacenamiento')`

Como estas 3 combinaciones de datos son **100% idénticas** en ambas sucursales, `UNION` las detectó como duplicadas y conservó solo un registro por cada una ($14 - 3 = 11$ registros únicos).

>  **El caso especial de la Webcam:**
> * La *Webcam HD 1080p* de la Sucursal Norte tiene `id_producto = 107`.
> * La *Webcam HD 1080p* de la Sucursal Sur tiene `id_producto = 111`.
> 
> Como sus **IDs son distintos**, la fila NO es idéntica a nivel de registro. Por lo tanto, `UNION` conserva ambas filas en la lista de catálogo. Esto demuestra que **UNION no deduplica productos, deduplica filas completas**.

---

## 2. Rendimiento y Eficiencia: `UNION` vs `UNION ALL`

`UNION ALL` es técnicamente **más eficiente y rápido** que `UNION` por el mecanismo interno de ejecución:

1. **`UNION ALL` (Simplemente apila):** Lee las filas de la Consulta A y pega inmediatamente debajo las filas de la Consulta B. No examina los datos ni realiza operaciones de comparación. Su complejidad algorítmica es lineal $\mathcal{O}(N)$.
2. **`UNION` (Apila + Ordena + Deduplica):** Para eliminar duplicados, el motor SQL primero junta los datos, pero luego debe realizar un proceso de **ordenamiento/hash (`Distinct` / `Sort`)** para comparar columna por columna si la fila ya existía en el resultado. Esta operación consume más memoria RAM y CPU, con una complejidad típica de $\mathcal{O}(N \log N)$.

---

## 3. Casos de Uso Reales en el Negocio

### Usos de `UNION` (Deduplicación necesaria)
* **Consolidación de Contactos para Email Marketing:** Juntar las listas de prospectos de tres ferias comerciales distintas para enviar una campaña masiva. Si un cliente asistió a dos ferias, `UNION` evita enviarle un correo repetido.
* **Maestro Único de Proveedores:** Unificar las listas de proveedores de distintos departamentos (Compras, Logística, Mantenimiento) para generar un directorio institucional único.

### Usos de `UNION ALL` (Preservación completa de registros)
* **Consolidación de Históricos Transaccionales:** Unir las tablas de ventas mensuales (`ventas_enero`, `ventas_febrero`, etc.) para calcular los ingresos anuales. Si se usara `UNION`, dos ventas independientes de distinta persona pero por el mismo importe y hora exacta podrían borrarse por error.
* **Alimentación de Modelos de Machine Learning / Datasets:** Juntar registros de logs de servidores de múltiples clusters para analizar patrones globales de comportamiento o entrenar modelos con todo el volumen disponible.

---

## 4. Incompatibilidad de Columnas y Errores en SQL

Si las sentencias `SELECT` conectadas por un `UNION` no coinciden en **número** o **tipo de datos**, el motor de base de datos interrumpirá la ejecución devolviendo un error de sintaxis/estructural:

1. **Diferente Número de Columnas:**
   * *Ejemplo:* `SELECT id, nombre FROM A UNION SELECT id, nombre, precio FROM B;`
   * *Error típico:* `ERROR: EACH UNION query must have the same number of columns` (SQL Server / PostgreSQL / MySQL).
2. **Diferente Tipo de Datos Incompatible:**
   * *Ejemplo:* Si la Columna 2 de la primera consulta es `VARCHAR` (Nombre) y en la segunda consulta es `INT` (Stock).
   * *Error típico:* `ERROR: Conversion failed when converting the varchar value... to data type int` (El motor intenta castear los datos y falla).
