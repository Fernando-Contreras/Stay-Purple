# Mapa del tutorial de Stay Purple

Para que Juan y Claude hablen de lo mismo: qué parte es, cuándo sale, qué dice y cómo avanza.
Los textos son los de español (los de inglés viven junto a ellos en `index.html`, `T.en` / `T.es`).
Tocar «Stay Purple» abre las reglas; ahí están modo claro/oscuro, idioma y 🎓. El 🎓 abre la lista de partes (✅ vista / ⚪ pendiente) y deja repetir cada una.

**Cómo avanza un paso:** `Siguiente` = botón Siguiente · `hacer` = lo avanza una acción real (se prende el resaltado) ·
`tocar` = hay que presionar justo lo resaltado · `formulario` = vive dentro del formulario de nueva tarea (Atrás recorre solo esos pasos).

**Reglas que conviene recordar**
- Con las reglas abiertas («Stay Purple») el tutorial se esconde; regresa al cerrarlas.
- La última burbuja de cualquier tour dice «Entendido».
- La bienvenida (`hi`), la última burbuja (`next1`) y los tours no traen Pausar. `next1` tampoco trae Saltar.
- Durante la parte 1 solo se ve el Plan (y Puntaje en los pasos `rew` y `where`): Puntaje, Estadísticas, Diario, pomodoro y lo demás aparecen al terminarla o saltarla (`FEATURE_STAGE`). Las Metas sí se ven. Si alguien la pausa y vuelve otro día, se abre todo.
- Pestañas: Plan · Puntaje · Estadísticas · Diario. El calendario del mes, la nota de cada día y Editar Historial viven en Diario. En el calendario, cada día guarda la stoa que construiste (morado = completa).
- Solo la parte 1 se lanza sola (cuenta nueva o invitado). Al terminar o saltarla queda todo abierto.
- **Ningún tour sale solo** (2026-12-24, un tester dijo que era mucho texto). Cada lugar tiene un **?** chiquito (`helpBtn(id)`): al tocarlo sale su explicación ahí mismo, sin cerrar ni borrar nada. Un puntito marca los que alguien nuevo no ha abierto; las cuentas viejas ven el ? sin puntito.
- **Plan sencillo para los nuevos** (`onboard.simple`): solo el día y la lista. Metas, pomodoro, cronómetro, calendario, avisos, filtros, vistas y buscador están en «Ver más» (`onboard.more`, se recuerda). Mientras está cerrado no se esconden tareas por su hora. Las cuentas que ya existían no tienen `simple` y ven todo como siempre.
- La parte 1 usa una sola tarea: al tacharla el día queda en 100% y llueven lavandas. Si la persona hizo más de una y faltan, `end` dice `tut1-notyet`.
- El tutorial cuenta una tarea como hecha con la misma regla que el color del día (`plannerTodayStats`): marcada hoy y sin otra vuelta pendiente hoy.
- Cada burbuja trae una barrita de avance debajo del título: se ve cuánto falta sin leer números.
- «⏸ Pausar» y «Saltar» van arriba a la derecha de la burbuja, en chiquito. Abajo solo quedan ← Atrás y Siguiente, en un renglón: la burbuja es más baja y tapa menos.
- Si la burbuja aún taparía lo iluminado y sí cabe arriba de ella, la página sube sola lo justo. Lo que es más alto que la pantalla (Rachas) sí queda tapado en parte.
- En celular la barra de pestañas va pegada abajo: lo que el tutorial señala nunca se queda debajo de ella (si no, el dedo cae en otra pestaña).
- Tour de Metas (2026-12-24, idea de Juan): 3 pasos y nada que escribir. `goalAdd` trae la meta ya llena y automática («6 días sin rojo»; si a la semana le queda 1 día, «Dormir 7 h»): es de ejemplo y no se puede tocar. `tutGoalForm` la vuelve a llenar si la pantalla se redibuja. Con las 5 metas de la semana llenas, ese paso se salta. Luego `goalLink` (el ＋ que liga tareas; se salta si no hay metas), `goalMore` (Manual y 🪄) y `goalHow` (los cuadritos del Plan).
- «Saltar» no pregunta nada: un toque y ya.
- Las partes 2 y 3 largas ya no existen (2026-12-24): los pasos de cada tour están escritos en `TOURS`.
- **La parte 1 siempre es práctica** (`run.prac`, 2026-12-26, duda de Jo): se escribe, se cronometra y se tacha una tarea, pero en una copia que se tira al acabar. No deja nada: ni tarea, ni tiempo, ni puntos, ni borrados. Se puede repetir cuantas veces sea, también en cuentas viejas. En pausa la app es la real y la copia espera (`st_tut_prac`, solo en ese aparato y ese día). El título dice «🧪 Práctica».
- **Repasar los tours desde el 🎓 solo es leer** (`run.replay`): nada se puede tocar ni escribir, así que no crea ni cuenta nada. La primera burbuja lo dice y el título lleva «👀 Repaso». Los pasos que solo piden tocar algo (`act`) no salen. En Cuadrantes se muestran las cuatro cajas mientras se lee y luego vuelve la vista de antes.
- Los tours del ? tampoco crean ni registran nada: Puntaje y la meta de ejemplo solo se ven. Al terminar no redibujan: lo que la persona ya había escrito en el formulario se queda.

## Parte 1 · Lo esencial (8 pasos)

Idea de Juan (2026-12-26): empezar de verdad algo postergado, 2 minutos, y premiarse por haber empezado.

| Paso | Cómo avanza | Texto |
|---|---|---|
| `hi` | Empezar | Te damos la bienvenida a Stay Purple 💜 ⏎ Vamos a empezar eso que llevas días postergando. ⏎ Es práctica: nada cuenta ni se guarda. |
| `type` | hacer | ¿Qué llevas días postergando? ⏎ 📦 ordenar, ✉️ contestar, 📞 hacer una cita… ⏎ Escríbelo y toca «Agregar». *(ya trae «📦 Ordenar el clóset» seleccionado)* |
| `time` | tocar ⏱ | Haz solo 2 minutos de lo más importante. ⏎ Toca ⏱ para empezar. |
| `tick` | tachar | ¡Ve y hazlo! Aquí te espero. ⏎ Con 2 minutos ya cumpliste. Luego regresa y táchalo: el cronómetro se detiene solo. *(se puede cerrar la app: al volver sigue aquí. La burbuja no tapa la tarea: se ve correr el reloj)* |
| `end` | Siguiente | ¡Súper! Así se ve un día morado 🟣 ⏎ Lo difícil era empezar. |
| `rew` | registrar o Siguiente | Date una recompensa por haber empezado 🎁 y qué es ☕, 🌐 y 💦. *(abre Puntaje, solo con las recompensas: `opens`)* |
| `where` | Siguiente | Tus recompensas viven aquí, en 🏆 Puntaje. ⏎ Regresa cuando se te antoje una. *(señala la pestaña)* |
| `next1` | tocar ＋ o ¡Listo! | Era práctica: no se guardó nada. ⏎ ¿Dudas con una sección? Toca su ? ⏎ Ahora toca ＋ y agrega tu primera tarea de verdad 💜 *(señala el ＋: al tocarlo acaba la práctica y se abre el formulario de verdad. A una cuenta con más de 10 días le señala el nombre y habla del 🎓)* |

## Tours

Los ? solo salen los primeros 10 días registrados. Después, los tours se abren desde 🎓.

| Tour | Dónde está su ? | Pasos (ids) |
|---|---|---|
| Tu día `day` | En Plan, junto a «Recordatorios» | dCol (colores), dFlag (🏁🏆🏁), dTime (⏱) |
| Puntaje `score` | Junto a «Puntaje» | points, streak, sleep (🌙/☀️ hacen la cuenta, o las horas a mano; 2026-12-27), work, rewards, rewards2 |
| Pomodoro `pomo` | Título del Pomodoro | pomoNote |
| Cronómetro `sw` | Título del Cronómetro | swNote |
| Vacación `vac` | Dentro de la ventana 🏖️ | vacNote: «Vacación: pagas puntos y el día sube un color (nunca rojo). Tus rachas buenas no se pierden y las recompensas van a precio base… Una semana cuesta lo que ahorraste en 30 días.» (un solo paso) |
| Estadísticas `stats` | En la Balanza | balance, tlCard, statsIn |
| Medallas `medals` | Título de la caja de medallas, en Estadísticas | medalIn: son por días seguidos, no por puntos (2026-12-29, idea de Jo) |
| Metas `goals` | Título de la ventana de Metas | goalAdd, goalLink, goalMore |
| Diario `diary` | Junto al mes | month, diary, dHist |
| Tu semana `week` | Título de 📊 | weekIn |
| Tu lista `list` | Al final de los botones de la lista (Este día/Todos, ☰▦✜, orden, horas) | listNote: «Estos botones solo cambian cómo ves tu lista… Tus puntos no cambian.» · listQuad: ✜ y la matriz de Eisenhower (2026-12-26, idea de Jo) |
| Cuadrantes `quad` | El mismo ?, con ✜ puesto | quadIn (qué es cada caja y cómo mover una tarea) |
| Formulario completo `form` | Título del formulario | fNlp (fecha en el nombre), fTags (qué es 🏁🏆🏁, 🌞🌻 y 👔💼), fQuad (qué es cada cuadrante), fRep |
| Calendario del día `cal` | Título de 🕒 | dayIn, dayMove, dayWand |
| Etiquetas `tags` | Junto a «Filtrar por etiqueta» | tagsNote |
| Elegir varias `select` | En la barra de ☑ | selIn |

Los textos de cada paso salen de las claves `tr-*`, `tut2-*`, `tut3-*`, `tour-*` en `index.html`.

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
- Prueba desde la nube (sin la PC de Juan) hecha el 2026-12-09: la app cargó sin errores y este cambio se subió desde la nube.

- 💼 Trabajo automático: el tag de arranque `👔💼` marca tareas de trabajo. El tiempo cronometrado en ellas (`timeLog`, `workAutoMin`) se suma solo al Trabajo del día; a mano se pueden agregar varias entradas (`work.ents`, cada una con ✕). `workDuration` = entradas + cronómetro. Solo el día de hoy se recalcula solo; los días cerrados quedan como se guardaron. Tutorial de Puntaje (`tr-work`), reglas y hint del tag actualizados.
- 💼 Trabajo por horas: escribir «Empecé» y «Terminé», o solo las horas (sin botón ▶/⏹ desde 2026-12-29: para eso está el ⏱ de una tarea). Varios tramos se suman. Lo cronometrado con `👔💼` dentro del tramo no se paga doble.
- 😴 Sueño: Temprano y Tarde van juntos con su hora (<11pm, >1am) y un solo ✏️ para cambiarlas.
- Tareas: «＋ nota» y «＋ subtarea» van en el renglón de la fecha.

## Metas automáticas
- En Metas, el botón «🤖 Meta automática» mide horas o veces de una tarea, días de un hábito, días sin algo, o llegar a una racha. Se marca sola y muestra una barra. No cuenta lo que hiciste antes de escribirla.
- Las de días pagan 1,000 por día en un banco: caen juntos al llegar al número; si se corta antes, 25%.
- Si una meta con banco se cierra sin cumplirse sale una tarjeta con lo cobrado y un botón para intentarla otra vez con 80% de la meta.
- Tocar la pestaña en la que ya estás: si estás arriba te baja hasta abajo; si no, te sube.
- Metas de promedio: «📉 Promedio por día» (bajar o subir tus horas de sueño, de trabajo, una recompensa…) medido en 7, 30 o 90 días, contados desde que la escribes. Se cumple sola al lograrlo. Las de dormir temprano o tarde se dicen en noches («al menos 3 de cada 30»), no en %. Mientras corren sus días, la barra son los días y abajo dice «✓ Vas bien» si toca.
- Metas de horas o veces: pagan máximo 1,000 por cada hora o vez pedida; las de sueño, por cada 8 horas (`gaCap`).
- La cinta de metas que rueda en Plan solo muestra las que no están abajo, en «Meta del día». Si todas están abajo, no sale.
- Cada meta abierta dice «⏳ quedan 6 días» (hoy cuenta), sin fecha.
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
- Metas: «🪄 Ponme una» escribe la meta automática que tienes más cerca. Otro toque, otra meta. Se puede deshacer en el aviso. No pone dos que sean el mismo esfuerzo (pomodoros y trabajo; metas del día y días sin rojo). En las semanales también propone darle más tiempo que la semana pasada a tus tareas 🏁 que se repiten.

## Repaso del 2026-12-24
- Los tours bajaron a menos de la mitad de pasos, una idea por burbuja. Nadie tiene que crear nada para aprender.
- `goalMore` menciona 🪄 «Ponme una»; `statsIn`, el wrapped; `half` y `end`, la stoa junto al nombre. El cuadrante 4 dice «suéltala» en todos lados (antes, a veces «postérgala»).
- El nombre es dorado y «Purple» late dos veces, como un corazón, en morado con cada tarea o pomodoro (`nameLit`).

**Dejar listas tareas para otro día** (2026-12-27, duda de Jo): no va en el tutorial. Al elegir una fecha futura, el formulario dice ahí mismo cuándo sale y cada cuánto se repite (`add-later`), y al agregarla sale «Guardado para el…». El ? del formulario (`fRep`) también lo cuenta.
