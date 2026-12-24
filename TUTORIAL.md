# Mapa del tutorial de Stay Purple

Para que Juan y Claude hablen de lo mismo: qué parte es, cuándo sale, qué dice y cómo avanza.
Los textos son los de español (los de inglés viven junto a ellos en `index.html`, `T.en` / `T.es`).
Tocar «Stay Purple» abre las reglas; ahí están modo claro/oscuro, idioma y 🎓. El 🎓 abre la lista de partes (✅ vista / ⚪ pendiente) y deja repetir cada una.

**Cómo avanza un paso:** `Siguiente` = botón Siguiente · `hacer` = lo avanza una acción real (se prende el resaltado) ·
`tocar` = hay que presionar justo lo resaltado · `formulario` = vive dentro del formulario de nueva tarea (Atrás recorre solo esos pasos).

**Reglas que conviene recordar**
- Con las reglas abiertas («Stay Purple») el tutorial se esconde; regresa al cerrarlas.
- Un tour de una sola burbuja no trae Pausar, y la última burbuja de cualquier tour dice «Entendido».
- La bienvenida (`hi`) no trae Pausar (aún no empieza nada; Saltar sí se queda). La última burbuja de la parte 1 (`next1`) no trae Pausar ni Saltar: solo ← Atrás y ¡Listo!.
- Durante la parte 1 solo se ve el Plan: Puntaje, Estadísticas, Diario, pomodoro y lo demás aparecen al terminarla o saltarla (`FEATURE_STAGE`). Las Metas sí se ven, porque `flagged` habla de ellas. Si alguien la pausa y vuelve otro día, se abre todo.
- Pestañas: Plan · Puntaje · Estadísticas · Diario. El calendario del mes, la nota de cada día y Editar Historial viven en Diario.
- Parte 1 se lanza sola con una cuenta nueva o invitado. Al terminar (o al saltarla) queda todo abierto y se prenden los tours.
- Los tours salen la primera vez que se toca cada lugar. Saltar un tour lo cuenta como visto. Se pueden apagar desde el 🎓 (dentro de «Stay Purple»).
- Primero se crean **las dos** tareas y después se hace la primera (idea de Juan, 2026-12-24). Así se ven los colores en orden: 🔴 0 de 2, 🟡 1 de 2, 🟣 2 de 2. Antes el vaso de agua se hacía cuando era la única tarea: el día saltaba a morado y la lluvia caía antes de tiempo. La primera (💧💧💧 / nota «Tomar un vaso de agua») se repite cada día: al detener su ⏱ se marca hecha, y `tick` se salta.
- El tutorial cuenta una tarea como hecha con la misma regla que el color del día (`plannerTodayStats`): marcada hoy y sin otra vuelta pendiente hoy.
- Cada burbuja trae una barrita de avance debajo del título: se ve cuánto falta sin leer números.
- «⏸ Pausar» y «Saltar» van arriba a la derecha de la burbuja, en chiquito. Abajo solo quedan ← Atrás y Siguiente, en un renglón: la burbuja es más baja y tapa menos.
- Si la burbuja aún taparía lo iluminado y sí cabe arriba de ella, la página sube sola lo justo. Lo que es más alto que la pantalla (Rachas) sí queda tapado en parte.
- La parte 1 ya no enseña los botones de vista ni pide desmarcar la 🏁: lo primero es el tour «Tu lista»; para metas, el tour de Metas crea su propio paso 🏁 si no hay uno abierto (`tutHasStep`).
- En celular la barra de pestañas va pegada abajo: lo que el tutorial señala nunca se queda debajo de ella (si no, el dedo cae en otra pestaña). En `doIt`/`stopIt` la burbuja se pone arriba de la tarea para que se vea su nombre (`clear: tutTaskRow`).
- En el tour de Metas, `goalPick` ilumina **el botón de tu paso** (la 🏁 abierta) y dice «Toca tu paso para ligarlo a la meta» (antes: toda la lista y «Elige tu 🏁», con dos 🏁 a la vista).
- En el tour de Metas, `goalAuto` enseña las metas que Stay Purple cuenta sola: «Stay Purple también cuenta metas por ti 🤖 ⏎ Ejemplo: tus horas dormidas. Al llegar al número, se marca sola. ⏎ Toca «Crear», o Siguiente si no la quieres.» El formulario sale abierto y lleno (7 h por cada día que queda). Avanza solo al crearla, o con Siguiente.
- Los ejemplos de `goalAdd` son de metas que se marcan a mano: «Correr 5 km el sábado» o «Leer 50 páginas». (Antes decía «40 pomodoros», que parecía contarse solo y no.)
- De noche las horas sugeridas de los ejemplos quedan 23:30 y 23:59, para que «Te la puse más tarde» siga siendo cierto.
- Las partes 2 y 3 largas siguen en el código (`TUT_STAGES[2]`, `[3]`) solo como fuente de los pasos de los tours.

## Parte 1 · Lo esencial (20 pasos; antes 27)

| Paso | Cómo avanza | Texto |
|---|---|---|
| `hi` | Siguiente | Te damos la bienvenida a Stay Purple 💜 ⏎ Tu día = una lista de tareas y un color. ⏎ Lo esencial toma 2 minutos. *(sale sobre Plan, arriba)* |
| `plus` | hacer | Hagamos tu lista. Toca ＋. |
| `type` | formulario | Te dejé un ejemplo: 💧💧💧 = tomar un vaso de agua. ⏎ Con emojis, tus tareas se leen de un vistazo. |
| `time` | formulario | Te sugerí una hora. Cámbiala si quieres. |
| `rep` | formulario | Se repite cada día: mañana vuelve sola. |
| `addIt` | formulario | Toca «Agregar». |
| `plus2` | hacer | Falta otra: lo más importante de hoy. Toca ＋. |
| `flag` | formulario | Toca el tag 🏁🏆🏁: así esta es tu Meta del día. *(señala el chip del tag; ya no hay casilla)* |
| `type2` | formulario | Otro ejemplo: 🏃🏃🏃 (nota: «Salir a correr»). |
| `time2` | formulario | Te la puse más tarde. Cámbiala si quieres. |
| `addIt2` | formulario | Toca «Agregar». |
| `flagged` | Siguiente | Aquí salen tus metas grandes (semana, trimestre, año). ⏎ Tu 🏁 aún no tiene, por eso el ⚠️. La creas después. |
| `colour` | Siguiente | Este es tu día. Rojo = nada hecho. ⏎ La meta: salir del rojo. ⏎ ¿Haces todo? La app entera se pinta de morado 💜 *(alt con 1 hecha: Mitad hecha: amarillo 🟡 y se prende el fuego azul. ⏎ Cada día sin rojo suma a tu racha. ⏎ ¿Ves tu stoa 🏛️ junto al nombre? Cada tarea le pone una pieza.)* |
| `doIt` | hacer | Ahora haz esta de verdad: toca su ⏱, hazla y regresa. |
| `stopIt` | hacer | Toca ⏹. Tu tiempo se guarda y la tarea queda hecha ✅. |
| `tick` | hacer | Marca esta tarea como hecha. *(se salta si el ⏱ ya la marcó)* |
| `half` | Siguiente | (mismo texto que el alt de `colour`; se salta si ya salió) |
| `tick2` | hacer | Ahora marca tu 🏁. |
| `end` | Siguiente | Todo hecho: 🟣 100% 🎉 Tu stoa está completa: tócala cuando quieras para repetir la fiesta. ⏎ Tu color = cuánto terminas: ⏎ 🔴 menos de 50% · 🟡 50% · 🟢 85% · 🟣 100% ⏎ Mejor color, más puntos. El rojo resta un poco. |
| `prefs` | tocar + cerrar, o Siguiente | Toca «Stay Purple» para ver las reglas, modo claro, idioma y repetir este 🎓 tutorial. *(si lo tocas, el tutorial se esconde mientras lees las reglas y avanza solo al cerrarlas)* |
| `next1` | Siguiente | ¡Listo! Ya sabes lo esencial ✅ ⏎ Toda la app está abierta. Cuando toques algo nuevo, te lo explico en corto. |
## Tours

| Tour | Se dispara | Pasos (ids) |
|---|---|---|
| Puntaje `score` | Al abrir Puntaje | points, streak, sleep, work, rewards, rewards2, rewGear, rewIn |
| Pomodoro `pomo` | Al tocar algo dentro de la tarjeta del Pomodoro | pomoNote |
| Cronómetro `sw` | Al tocar algo dentro de la tarjeta del Cronómetro | swGo, swStop, swAdd, swPick |
| Vacación `vac` | Al tocar el botón 🏖️ del Puntaje (abre un pop-up) | vacNote: «Vacación: pagas puntos y el día sube un color (nunca rojo). Tus rachas buenas no se pierden y las recompensas van a precio base… Una semana cuesta lo que ahorraste en 30 días.» (un solo paso) |
| Estadísticas `stats` | Al abrir Estadísticas | balance, stats, tlCard, tlRow, tlEntry, statsIn |
| Metas `goals` | Al abrir tus Metas (goalBack: «Toca un cuadrito para volver a tus metas.») | goalAdd, goalGo, stepPlus, stepType, stepGo, goalBack, goalLink, goalPick, goalDone, goalAuto, goalHow |
| Diario `diary` | Al abrir la pestaña Diario | month, diary, dTitle, dTpl, dSaved, dHist, dHistIn |
| Tu semana `week` | Al abrir 📊 Tu semana | weekIn |
| Tu lista `list` | Al tocar los botones de la lista (Este día/Todos, ☰▦✜, orden, horas) | listNote: «Estos botones solo cambian cómo ves tu lista… Tus puntos no cambian.» (un solo paso, botón Entendido) |
| Cuadrantes `quad` | Al elegir ✜ cuadrantes | quadIn, quadPlus, fQuad, quadAdd, quadEnd (crea una tarea nueva con cuadrante) |
| Formulario completo `form` | Al abrir ＋ después de la parte 1 | fNlp, fNlpGo, fTags (qué es 🏁🏆🏁, 🌞🌻 y 👔💼), fQuad (qué es cada tag de cuadrante: hazla ya / agéndala / delégala / suéltala), fRep, fMorn (señala el tag 🌞🌻), fAdd |
| Calendario del día `cal` | Al abrir 🕒 | dayIn, dayMove, dayOff, dayOrder, dayDone |
| Etiquetas `tags` | Al tocar una etiqueta | tagsNote |
| Elegir varias `select` | Al activar ☑ | selIn |

Los textos de cada paso salen de las claves `tut2-*`, `tut3-*`, `tour-*` en `index.html`.

## Tags especiales (desde 2026-12-11)
- 🏁🏆🏁 Meta del día · 🌞🌻 Rutina de la mañana · 👔💼 Trabajo · 🚨1️⃣ 👑2️⃣ 🤖3️⃣ 🤏🏼4️⃣ cuadrantes.
- El tag es la marca: en los formularios ya no hay casillas 🏁 ni 🌅, ni cajita de cuadrante. Todo se elige con su tag, y solo cabe un cuadrante (el segundo reemplaza al primero).
- En compu, al pasar el mouse sobre un tag especial sale qué significa.
- Siempre salen primero, con 🔒: no se pueden renombrar ni borrar.
- Por dentro siguen `flagged`, `morning` y `priority`, que se calculan del tag (`syncSpecial`). Las tareas viejas recibieron su tag solas (`reconcileSpecialTags`), sin perder nada.
- Los tags se ven desde la etapa 1, porque la parte 1 enseña la meta del día con su tag.

## Reglas (pop-up de «Stay Purple»)
- El color paga con una racha por nivel (`colorTier`): 🟡 días sin rojo · 🟢 verde o más · 🟣 solo morado · 🔴 rojos seguidos. Base: 🟣 +100 · 🟢 +40 · 🟡 +10 · 🔴 −10, por la raíz de su racha.
- Las recompensas suben ×1…×7 en 7 días y después siguen con raíz (`capPenStreak`): 28 días ×14 · 100 días ×26.
- 🏖️ Vacación (`vacBuy`; botón 🏖️ en la tarjeta de Puntaje abre un pop-up con hoy y 3 días atrás; en Editar historial, cualquier día pasado): un día pagado no es rojo ni "sin registrar"; las rachas buenas se pausan (no rompen ni suben); el color sube un escalón; las recompensas de ese día van a precio base. Precio = base (lo que ahorraste en 30 días ÷ 17.5; mínimo, un día bueno; cada día seguido +50%) + rachas que salva + la mitad de lo que ahorras en recompensas, y nunca cuesta menos de la mitad de la base. Se compra con lo ahorrado en esos 30 días, no con el total. Solo se compra si tienes los puntos (total ≥ precio). Un día viejo suma lo que su racha te devolvería. Se puede quitar. No se compra por adelantado (decisión de Juan: el precio cambiaría con su disciplina).
- Viven en `renderRules` en `index.html`. Cada cambio de puntos, restas, pomodoro o balanza se actualiza ahí: corto, simple y para dummies.

## Pendiente / por revisar juntos
- Probar todo en celular (burbuja, ventanas, scroll).
- Quién decide qué tour sale primero si dos coinciden (hoy: el orden de la tabla).
- El tour de Cuadrantes siempre crea una tarea nueva; no pide editar una existente.
- Prueba desde la nube (sin la PC de Juan) hecha el 2026-12-09: la app cargó sin errores y este cambio se subió desde la nube.

- 💼 Trabajo automático: el tag de arranque `👔💼` marca tareas de trabajo. El tiempo cronometrado en ellas (`timeLog`, `workAutoMin`) se suma solo al Trabajo del día; a mano se pueden agregar varias entradas (`work.ents`, cada una con ✕). `workDuration` = entradas + cronómetro. Solo el día de hoy se recalcula solo; los días cerrados quedan como se guardaron. Tutorial de Puntaje (`tut2-work`), reglas y hint del tag actualizados.

## Metas automáticas
- En Metas, el botón «🤖 Meta automática» mide horas o veces de una tarea, días de un hábito, días sin algo, o llegar a una racha. Se marca sola y muestra una barra. No cuenta lo que hiciste antes de escribirla.
- Las de días pagan 1,000 por día en un banco: caen juntos al llegar al número; si se corta antes, 25%.
- Si una meta con banco se cierra sin cumplirse sale una tarjeta con lo cobrado y un botón para intentarla otra vez con 80% de la meta.
- Tocar la pestaña en la que ya estás: si estás arriba te baja hasta abajo; si no, te sube.
- Metas de promedio: «📉 Promedio por día» (bajar o subir tus horas de sueño, de trabajo, una recompensa…) medido en 7, 30 o 90 días, contados desde que la escribes. Se cumple sola al lograrlo.
- Metas de horas o veces: pagan máximo 1,000 por cada hora o vez pedida; las de sueño, por cada 8 horas (`gaCap`).
- La cinta de metas que rueda en Plan solo muestra las que no están abajo, en «Meta del día». Si todas están abajo, no sale.
- Las metas de días dicen «vale 3,000 · no baja»: pagan 1,000 por cada día pedido, sin importar cuándo.
- El nombre de una meta automática no se edita. En Plan, tocarlo abre la ventana de Metas justo en esa meta; el de una manual sí se edita ahí mismo.

## Wrapped (2026-12-22)
- En diciembre, tarjeta 🎁 hasta arriba de Estadísticas; el resto del año, un botón 📤 Compartir hasta abajo, arriba de «Reiniciar todo» (abre en el mes). Abre tu año o tu mes en imágenes verticales (1080×1920) para historias, con un solo botón: 📤 Compartir.
- Sale con 3 días registrados o más. No tiene tour: al abrir dice unos segundos «Toca a los lados. Deja presionado para pausar.»
- Ocupa toda la pantalla, como una historia: tocar a la izquierda regresa, lo demás avanza; deslizar hacia abajo cierra. En computadora hay flechas ‹ › a los lados.
- Se anima y avanza sola, como una historia (⏸ la pausa). 📤 Compartir graba desde la imagen que se ve hasta el final (mp4, menos de un minuto; se puede cancelar) y abre el menú de compartir; si el celular pide otro toque, el botón dice «Enviar video». Sin mp4 o con menos movimiento, comparte la imagen; si el navegador no sabe compartir, dice «Guardar» y descarga.
- Nunca muestra el diario. Los nombres de tareas solo salen en «Lo que más hice» y las recompensas solo en «Mis recompensas»; cada una tiene su botón: en «Mis recompensas» oculta los números, en «Lo que más hice» los nombres. La elección se recuerda y vale para el video.

## Las dos varitas 🪄 (2026-12-24)
- Calendario del día: «🪄 Acomodar» llena el día completo (también hoy, no solo lo que queda), a la hora en que sueles hacer cada tarea y con lo que sueles tardar. Sin tareas sueltas, el botón dice «🪄 De otra forma» y reparte el día otra vez. Nunca mueve las horas puestas a mano ni las tareas que se repiten cada ciertas horas.
- Metas: «🪄 Ponme una» escribe la meta automática que tienes más cerca. Otro toque, otra meta. Se puede deshacer en el aviso. No pone dos que sean el mismo esfuerzo (pomodoros y trabajo; metas del día y días sin rojo).

## Repaso del 2026-12-24
- `goalHow` menciona 🪄 «Ponme una»; `statsIn`, el wrapped; `half` y `end`, la stoa junto al nombre. El cuadrante 4 dice «suéltala» en todos lados (antes, a veces «postérgala»).
- El nombre es dorado y «Purple» se enciende morado un momento con cada tarea o pomodoro (`nameLit`).
