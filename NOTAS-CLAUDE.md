# Notas de Claude sobre Stoa (memoria compartida)

Este archivo es la memoria del proyecto que viaja con el repo.
Lo leen las sesiones de la PC y de la nube. **El repo es público: nada privado aquí.**

## Pendiente
- (nada por ahora)

## Notas
- 2026-12-09: probado que desde la nube se puede descargar, probar (modo invitado) y subir a `main`.
  Lo único que la nube no ve es la memoria local de la PC; por eso existe este archivo.

- 2026-12-09: se reescribió el historial una sola vez, con permiso de Juan, para quitar su correo de los commits viejos. El contenido de cada commit quedó idéntico. Si tienes una copia vieja del repo, vuelve a bajarla (`git fetch` + `git reset --hard origin/main`, solo si no tienes cambios tuyos sin subir). La regla de nunca forzar la subida sigue en pie.

### Cómo trabajar con Juan
- Aplica los cambios directo, sin pedir permiso, pero demuestra que no rompiste nada (prueba antes de subir).
- Haz commit y push sin preguntar, después de revisar qué entra.
- Nunca borres datos de Juan. En localStorage solo toca claves que empiezan con `st_`: en el mismo dominio viven otras apps (`tdg-`, `rose_`, `sb-`), y esas no se tocan.

### Textos de la app
- Todo texto debe entenderse a la primera lectura. Usa frases cortas y palabras de diario, y da el número directo. No expliques cómo se calcula.
- Cada texto vive dos veces en `index.html`: inglés primero (`T.en`), español después (`T.es`). Cambia los dos.
- Cada cambio que toque puntos, restas, pomodoro, balanza o dónde está un botón actualiza, en el mismo commit:
  - las reglas (`renderRules`, el pop-up de 🏛️ Stoa): arriba «Stoa en 1 minuto» y lo básico, siempre a la vista y muy corto; cada detalle va doblado en su tema (`more`). Para primerizos, sin palabras difíciles, ES y EN a la par;
  - el tutorial;
  - `TUTORIAL.md`.

### Editar `index.html` sin romperlo
- En Windows, nunca uses `Get-Content`/`Set-Content` ni `-replace` sobre el archivo: rompen todos los acentos. Usa un editor, o Node, con UTF-8. El archivo usa saltos de línea CRLF.
- Antes de `git add`, mira `git diff --stat` y `git diff`. Si hay líneas que no escribiste, son de otra sesión: no las subas a ciegas.
- Después de subir, revisa lo que quedó en el commit (`git show HEAD:index.html`), no tu copia: el push *es* la publicación.
- Mensaje de commit: sin BOM al inicio (si no, el título sale con un carácter invisible).

### Reglas de diseño que no se rompen
- **Racha vs. precio.** Un descuento (por pomodoros o por un día de buen color) solo cambia lo que *cuesta* un mal día. Nunca cambia si la racha avanza.
  - La racha avanza o no según `dayHasReward()`, con el piso fijo `FREE_MINS_BASE`.
  - El precio sale de `minsMult()` / `freeMinsFor(pomodoros)`.
  - Ya hubo un bug por mezclar las dos cosas.
- **Pomodoro.** Al iniciar el ⏱ de una tarea también arranca un pomodoro, y ese pomodoro sigue corriendo cuando la tarea se detiene. Es a propósito: Juan lo confirmó.
- **La semana va de lunes a domingo** (`periodBounds`).
- **Tags especiales** (desde 2026-12-11): 🏁🏆🏁 (meta del día), 🌞🌻 (mañana), 👔💼 (trabajo) y 🚨1️⃣ 👑2️⃣ 🤖3️⃣ 🤏🏼4️⃣ (cuadrantes).
  - El tag es la marca. `flagged`, `morning` y `priority` se derivan del tag en un solo lugar: `syncSpecial`, que se llama desde `addReminder` y `updateReminder`.
  - `reconcileSpecialTags` corre en cada `render`, después del pull. Solo **agrega**: una marca sin su tag gana el tag, y un tag sin su marca prende la marca. Así nada se pierde, ni con aparatos que tengan la versión vieja.
  - Las subtareas no heredan los especiales, salvo 💼.
  - Si escribes código nuevo que cambie esas marcas, hazlo con `updateReminder`, nunca directo.

### Puntos: recompensas y comodín (2026-12-11)
- Las rachas de recompensa suben ×1…×7 hasta el día 7 y después con raíz, sin tope (`capPenStreak`).
- **Vacación 🏖️** (`vacBuy`, `vacPrice`, `vacUndo`; botón 🏖️ en Puntaje abre un pop-up; también en Editar historial): un día pagado no es rojo ni "sin registrar".
  - Rachas buenas: el día 🏖️ no las rompe; si cumples, sí suben (la racha de color se salta el día). Recompensas y trasnoche a precio base; las rachas malas siguen contando. La mitad de lo ahorrado (contra el color propio del día, `vacFrom`) se cobra en la línea Vacación, en vivo (`score`/`liveParts`), así da igual qué se registra primero; `vacCost` guarda solo base + rescate.
  - Precio del primer día = `max(día bueno, ahorro de 30 días ÷ 17.5)`; cada día seguido +50%. El precio base sale del ahorro de 30 días contando desde HOY. **Solo se compra si el total de días cerrados (`vacTotal`) ≥ precio** (como dinero; los últimos 30 días no sirven para pagar porque el costo se anota en un día viejo y nunca les resta). **Precio = base + `vacRescue(k)`**: lo que las rachas rescatadas devuelven al recalcular desde ese día (así rescatar una racha de 90 días ya no es negocio). Hoy y ayer casi no suben. El día sube un color (`CALC.status(pct,flag,vac)`, se guarda `vacFrom` para deshacer); en el color no se cobra bono.
  - En el pop-up: hoy y 3 días atrás. En Editar historial: cualquier día pasado. No se compra por adelantado (Juan lo decidió: el precio cambiaría con su disciplina). Se puede quitar (un día sin registrar vuelve a ser −1,000).
  - Guarda `vac` y `vacCost` en el día; el costo se queda como se pagó.
  - Toda racha nueva que se agregue debe no romperse en días `vac` (ver `streakAtDay(..., skipVac)` y las funciones de `CALC.streaks`).

### Sincronización (desde el commit bceccfa)
- Ya no gana el último que guardó: se junta cosa por cosa, con merge de 3 vías.
- `st_sync_base` guarda huellas de lo que tenía la nube la última vez que los dos aparatos estuvieron de acuerdo.
  - Lo que cambió de un lado entra.
  - Lo que se borró de un lado y no se tocó del otro sigue borrado.
  - Lo que cambió en ambos lados: gana la edición más reciente.
- La escritura es un PATCH condicionado a `saved_at`.
- `st_sync_base` nunca va en `BACKUP_KEYS` y nunca se copia entre aparatos.
- Los arreglos necesitan `id` para juntarse elemento por elemento.
- Un día nuevo empieza con `_ts:0`.
- Para probar se usa un Supabase falso en Node, con dos pestañas (`localhost` y `127.0.0.1` = dos aparatos). Nunca contra la cuenta real.

### Tutorial
- La lista de tutoriales (🎓) se dibuja con las ventanas generales, no dentro de Plan: su botón sale en todas las pestañas (Jo, 2026-12-29).
- El mapa completo (pasos, textos, cuándo sale cada tour) está en `TUTORIAL.md`. Actualízalo con cada cambio.
- **Parte 1 «Lo esencial».** Se lanza sola en una cuenta nueva o en modo invitado. Al terminarla se desbloquea todo.
- **Los ?.** Nada sale solo después de la parte 1: cada lugar tiene un ? (`helpBtn`) que lo explica si se toca. Un lugar nuevo de la app lleva su ?, nunca un aviso que brinque. Solo salen los primeros 10 días registrados (`helpOn`); después, todo sigue en 🎓.
- **Plan sencillo** para cuentas nuevas (`onboard.simple`), con «Ver más». No cambia nada a las demás.
- **Inglés:** un solo estilo (color, no colour), y frases que diría alguien nativo: «streak», «View», «Early Night / Late Night» («slept late» es levantarse tarde), «Goals Crushed».
- Reglas de Juan:
  - Una sola cosa iluminada: siempre lo siguiente que hay que tocar.
  - Lo que el tutorial pide hacer avanza solo al hacerlo.
  - Lo que se enseña se debe poder tocar.
  - Claro, simple y conciso.
- Una tarea cuenta como hecha con la misma regla que el color del día (`plannerTodayStats`).
- Para probar como cuenta avanzada: `localStorage.st_dbg_stage='99'`.
- Repasar desde el 🎓 (`run.replay`) solo es leer: no puede crear nada en la cuenta. Juan los prueba en su cuenta real.
- Para saltar el tutorial en pruebas: `tutStop()`.
- Los pasos que corren (`TUT.run.steps`) son copias de `TUT_STAGES`: cambiar `TUT_STAGES` a media corrida no les llega.
- Con las reglas abiertas (`showRules`) el tutorial se esconde; `prefs` avanza al cerrarlas.
- Cada miércoles en la noche una tarea programada hace una mejora enfocada al tutorial.

### Ver la app en celular
- En vertical, nada debe encimarse.
- Pruébala en 320, 360, 375, 390 y 430 de ancho:
  - las 4 pestañas;
  - las vistas ☰ ▦ ✜;
  - las ventanas.
- Las burbujas flotantes (cronómetro y pomodoro) dan espacio extra al final de la página.

### Trabajo automático (2026-12-11)
- Tag de arranque `👔💼` (`WORK_STARTER`). `isWorkTask(rid)` (también por el padre) y `workAutoMin(día)` suman el `timeLog` de esas tareas.
- `STATE.today.work = {workDuration, ents:[{id,min,at}], auto}`; `syncPlannerToToday` deja `workDuration = suma(ents) + auto`. Lo viejo (un solo número) pasa a ser la primera entrada.
- La tarjeta de Trabajo AGREGA (antes sobrescribía) y cada entrada se quita con ✕. Editar Historial de días cerrados sigue usando un solo total.
- Limitación: si se edita el cronómetro de un día ya cerrado, su Trabajo no se recalcula.

## Metas automáticas (2026-12-22)
- `g.auto = {t, ...}` en una meta: se marca sola. Tipos: `hours`/`times` (tarea), `work` (horas de Trabajo) = ESFUERZO; `days`/`taskdays`/`without`/`streak` = DÍAS (banco).
- Todo cuenta desde `g.start`, nunca antes. `gaEval(g)` calcula; `autoGoalsTick()` (al final de `render`) marca, reabre si se borra el dato y cierra.
- Esfuerzo paga como siempre (base × días que quedan). Días: banco de 1,000 por día, se paga junto al llegar al número; si se acaba el periodo o se rompen los seguidos, 25% (`GOAL_KEEP`). `goalPoints` lee `g.points` en las de banco.
- Los logs (`log`, `timeLog`) se recortan: lo visto se copia a `g.auto.seen[fecha]`.
- Hábitos salen de `MEDAL_KINDS`; "sin" son los de `rw`. Hoy no cuenta ni rompe hasta que cierra el día (salvo un "sin" ya registrado).
- Racha: `base` = racha de hoy; solo deja metas alcanzables (n − base ≤ días del periodo). `toggleGoal` no hace nada en una automática.
- Lo de hoy antes de crear la meta NO cuenta: las de esfuerzo guardan `auto.b0` (lo que había hoy) y lo restan el día de inicio; las de días guardan `auto.skip` (hoy ya decidido). Al cerrarse una de banco sale `showGoalClosed` (una vez, `g.closedSeen`) con botón para reintentar al 80% (`gaRetryPlan`).
- Cuadrante 3 pasó de 🤖3️⃣ a 🤝3️⃣ (2026-12-22). `QUAD_LEGACY` sigue entendiendo el viejo y `migrateQuadTag` lo mueve cada vez que lo encuentra (tareas, biblioteca, filtro, log).
- Botón de pestaña ya activa: arriba → baja hasta el fondo; en otro lugar → sube.
- CAMBIO (2026-12-22): lo que ya hiciste HOY sí cuenta en una meta automática (se quitaron `b0`/`skip`, salvo `skip` en rachas). Lo que no se puede es escribir una meta que ya cumples: `addAutoGoal` la borra y devuelve 'met'.
- La compra de vacación muestra un recibo (`vacReceipt`): precio base, rachas que salva, mitad de recompensas y total; en el `confirm` y en el tooltip del botón.
- Meta de promedio `{t:'avg',m,dir,n,win,a0}`: promedio diario de los últimos `win` días CERRADOS (7/30/90; semana solo 7, trimestre 7/30/90, año 30/90). Días sin registrar no cuentan como cero y hacen falta ≥80% de días reales. Se cumple el primer día cuya ventana ya cumple; paga como las de esfuerzo (base × días que quedan; tarde = el mínimo). `a0` es el promedio al crearla, para la barra. Métricas: sueño, trabajo, pomodoros, trasnoche %, dormir temprano % y cada recompensa (minutos → horas).
- NOMBRE (2026-12-22): la app se llama **Stoa** (antes Stoic) en todo lo que ve la gente: título, encabezado, textos ES/EN, manifiesto, notificaciones. NO cambió: la carpeta/repo `Stoic`, la URL `/Stoic/`, las llaves `st_*`, los ids internos (`stoic-title`) ni la extensión «Stoic Block». Stoa = el pórtico donde enseñaban los estoicos.
- La extensión es **Stoa Block** (v0.2.1). Siguen con nombre viejo, a propósito: la tabla `stoic_data` de Supabase, `stoicDay`, `STOIC_URL` y los ids internos.
- La vacación muestra su desglose en una línea bajo cada día (`vacLine`: Base · Rachas · ½ recompensas) y el recibo completo en el confirm y el tooltip.

## Wrapped (2026-12-22)
- `renderWrappedCard`/`renderWrappedModal` en Estadísticas; `wrData` junta los números, `wrSlides` define cada imagen y `wrPaint(cv,s,T)` la dibuja en canvas: `T` = milisegundos en pantalla; sin `T` sale la imagen final, que es la que se comparte. El video (`record`) graba el canvas visible con MediaRecorder, solo mp4.
- Pantalla completa (2026-12-23): `.wr-ov`/`.wr-stage`. `fit()` acomoda la imagen (en celular a todo lo ancho, con `bg` pintando el mismo degradado hasta los bordes) y los controles van encima. Los toques viven en `panel`; los avisos salen con `say()`.
- Un solo botón (Juan, 2026-12-23): Compartir = video. No hay Guardar aparte: para la imagen, captura de pantalla (dejando presionado se esconden los botones). `navigator.share` exige un toque reciente; por eso existe «Enviar video» al terminar de grabar.
- El resumen lleva TODOS los colores con su número: solo «días verdes» hacía parecer que el resto fue rojo (Juan, 2026-12-23).
- **Privacidad:** es para publicar. Las recompensas van SOLO en la imagen «Mis recompensas» (Juan lo pidió), con botón para ocultar los NÚMEROS (lo que da pena es cuánto, no qué: Juan, 2026-12-23; `wrHidden`, se recuerda en el aparato); nunca en el resumen ni en rachas de «sin…» (`MEDAL_KINDS` con `rw`). Nunca notas ni diario.
- Lo importante va entre y=250 y y=1580: fuera de ahí, Instagram y WhatsApp ponen sus botones.
- En enero el año es el anterior; en los primeros 7 días del mes, el mes es el anterior. «Lo que más hice» sale del `log`, que se recorta, y por eso dice «desde el…».
- Una meta automatica de horas, veces o dias de tarea puede seguir VARIAS tareas a la vez (se suman): uto.tasks (ids); uto.task guarda la primera por compatibilidad. Ayudante: gaTasks(a).
- METAS (2026-12-22): un solo boton '+ Agregar meta' por columna; dentro, la lista de tipos y al final '☑️ Manual' (texto + boton, data-tut goal-in/goal-go; el tutorial abre el formulario en Manual). Cuadrante 3 vuelve a ser 🤖3️⃣ ('Delegala o automatizala'); 🤝3️⃣ migra solo a 🤖3️⃣. El boton de idioma volvio a las reglas (lo habia quitado por error el commit de sonidos).
- Meta de PROMEDIO (avg): paga 1,000 x los dias de su ventana (7/30/90), no x los dias que le quedan al periodo (goalWorthAt); tarde = 1,000. Limites de metas abiertas sin cambio: 5 semana, 5 trimestre, 10 año.
- Vacacion y metas automaticas: la vacacion NO perdona una racha mala (una meta de dias SIN algo se rompe aunque ese dia sea vacacion y hayas hecho la cosa); las rachas buenas se saltan el dia. Un dia de vacacion comprado en un dia sin datos (vacGap) no entra en los promedios como ceros.
- Metas automaticas: nuevo tipo 'sleep' (horas dormidas sumadas en el periodo, como las de trabajo; paga como las de esfuerzo) y las listas de habitos llevan emoji (gaKindLabel, GA_ICON; los de 'sin' usan el icono de su recompensa).
- Una meta automatica que sigue una tarea (horas/veces/dias de tarea) la sirve sola: goalIdsServed(r) = enlaces a mano + metas automaticas con esa tarea; asi la tarea con 🏁 ya no sale con 'Sin meta programada'. El ＋: ver `goalTakesTasks`.
- «Al servicio de» (formulario y barra de varias tareas) y el ＋ de Metas usan la misma regla, `goalTakesTasks`: metas manuales y automáticas que NO siguen una tarea (dormir temprano, días sin…). Las que ya eligieron tarea no aceptan otras (Juan, 2026-12-23). Un enlace ya hecho a mano se sigue viendo para poder quitarlo.
- CHOQUES ENTRE SISTEMAS (2026-12-22, arreglados):
  - Un día sin registrar corta TODAS las rachas, hoy y en el historial (`unbroken`, usado por `CALC.streaks` y `liveParts`). No calcules rachas por otro camino.
  - Una meta puede cerrarse en un día sin registrar y sus puntos cuentan (`liveParts` devuelve `gap` y `goals`).
  - El registro de tareas se corta por cantidad: `gaRefreshSeen` nunca baja lo copiado de su día más viejo.
  - Procrastinación: los primeros 30 min no rompen racha, medalla, meta ni wrapped (siempre `dayHasReward`).
  - Meta de promedio de una recompensa borrada (`gaOrphan`): ni se cumple ni se deshace.
  - `autoGoalsTick` usa el día en mano (`gaToday`), espera a estar sincronizado y guarda SIN estampar el día como cambiado.
- DECISIONES DE JUAN (2026-12-22), ya hechas:
  - Metas nuevas o editadas llevan `auto.r=1`. Promedio: toda la ventana va después de escribir la meta. Horas/veces/trabajo: máximo 1,000 por cada una; sueño: 1,000 por cada 8 h (`gaCap`). Las viejas conservan su regla y las manuales quedan a la honestidad.
  - Vacación y «sin X»: si lo haces, la medalla, la racha y la meta se rompen. Un día vacío con vacación se salta (`vacSkips`, `gaEmptyVac`): ni suma ni rompe ni paga.
  - Precio de la vacación: por el tamaño del bloque seguido, sin importar el orden de compra. La de hoy no cobra el rescate de rachas; así se queda. No se compra por adelantado.
- Metas automaticas en curso se pueden editar (lapiz junto al bote): cambia el numero y las tareas (hours/times/taskdays); conserva inicio, plazo y banco; si cambian las tareas, el avance de esas tareas se recalcula. Para medir otra cosa: borrar y crear otra. Metas cumplidas o cerradas no se editan. gaEditForm.
- Tope de la cadena sin vigilar (cronometro o 🔁): por defecto 4 h (POMO_CAP_H; antes 2 h cortaba sesiones de 3 h). Opciones: sin limite, 1,2,3,4,6,8 h; lo que Juan elija en el selector manda.
- Metas automaticas imposibles no se dejan escribir ni editar (gaImpossible): horas/trabajo/sueno mayores que dias restantes x 24; promedio de sueno o trabajo mayor a 24 h; promedio de trasnoche o madrugada mayor a 100%.

### Segunda revisión (2026-12-22), con pruebas al azar
- **Texto que escribe la persona nunca va directo a `dv()`/`el()`/`innerHTML`:** se dibuja como HTML. Usa `escapeHtml(...)`, `sp()` o `textContent`. `bt()` ya pone texto plano, así que sus etiquetas no aceptan HTML.
- Un día cerrado que cambió en dos aparatos se junta dato por dato (`mergeClosedDay`), usando la base de sincronización. Por eso las recompensas del historial guardan su `id`. Si falta algún `id`, gana el día más nuevo completo.
- `CALC.score` (hoy) y `CALC.liveParts` (historial) deben dar lo mismo. Tareas y 🍅 solo multiplican por su racha si hoy ya se cumplieron las 🏁 o corrió el cronómetro.
- La app usa su propia zona horaria (`appTZ`): para probar medianoche, avanza `CLOCK.now` hasta que cambie `todayKey()`.
- Los respaldos se llaman `stoa-respaldo-FECHA.json` (los viejos `stoic-respaldo-*` se siguen pudiendo importar). «Mi estoico» del Wrapped es la palabra, no el nombre: se queda.
- Metas automaticas: su nombre se recalcula de lo que miden (gaSyncTitle; renombrar una tarea renombra la meta; sin edicion a mano; '1 dia' en singular). El + y las fichas de tareas estan en TODAS las metas; la tarea que una meta automatica mide sale fija (sin X). El formulario de tarea ofrece las metas abiertas salvo las que ya siguen esa tarea.
- Record de tiempo en una tarea (tmSave): se compara el TOTAL DEL DIA de esa tarea contra los totales de otros dias, no cada registro suelto (30 min + 1 min = 31 min, no es record). Sigue pidiendo registro de al menos 30 s y haber un dia anterior. La linea de estadisticas (mas rapida/mas lenta) sigue contando registros sueltos.
- Vacación (2026-12-23): lo que te quedas del ahorro en recompensas tiene tope, medio precio base (`vacCharge`, `vacBase` en el día). Así nunca da puntos por los gustos. Vacaciones sin `vacBase` conservan la regla vieja (la mitad).
- Vacación: el ahorro cobrado tiene tope (`vacCharge`, `vacBase`) y, si se compra el mismo día (`vacSame`), se cobra lo que sube el color (`vacLift`). Nunca sale a favor. Esto manda sobre las notas viejas que dicen solo «la mitad».
- Velocidad: `todayKey` se guarda por minuto y zona; `unbrokenTo(hist,fecha)` guarda el historial ordenado y lo compara en cada llamada; `dateWords` reusa formateadores. No volver a ordenar el historial dentro de `liveParts`.
- `stoic-push` corre cada minuto: lee solo `planner->reminders` y `saved_at`, nunca el planner completo (gastaba ~260 MB al día de los 5 GB al mes gratis).
- Estadisticas de tiempo de una tarea (tsLine, fila de la tarea): 'veces' y 'total' cuentan registros; promedio, dia mas rapido y dia mas lento se calculan por DIA de esa tarea (daySecs/taskDaySecs). Igual que el record de tmSave.
- Nombre de una meta automática: nunca se escribe a mano. En Plan, tocarlo llama a `openGoal(id)` (abre Metas en esa meta). En Metas, ✏️ y 🗑 van uno arriba del otro.
- `goalWorthAt` en metas de días = base × días pedidos (en rachas, solo los que faltan desde `base`). Antes Plan mostraba ahí base × días que quedan, un número falso.
- DECISIONES DE JUAN (2026-12-23): cualquier día con un 🍅 sube la racha de pomodoros, también los automáticos y los puestos a mano (`pomRunDay`). El banner del Wrapped sale solo en diciembre; el resto del año es un botón 📤 Compartir hasta abajo, arriba de «Reiniciar todo».
- Palabras de Juan en las reglas: «precio base», no «precio normal»; «rachas positivas», no «rachas buenas». Sin órdenes: «Recuerda», no «No lo olvides».
- Barra de pestañas «estancada» a media pantalla en iPhone al bajar rápido (2026-12-23): se redibujaba la página mientras seguía deslizándose. Los redibujos automáticos esperan con `pageMoving()` (dentro de `isEditing()`), y al parar se reacomoda la barra. No se puede reproducir en Chromium: solo se confirma en el iPhone.
- `render()` deja `minHeight` en `#root` mientras lo vacía y luego regresa el scroll: vacío, el celular se iba hasta arriba.
- Aviso «Meta cerrada» (2026-12-23): salen todos en cuanto se cierran, uno tras otro, nunca sobre una ventana abierta ni de una meta borrada. Antes salía uno por redibujo y aparecía al borrar otra meta. Sin puntos en el banco no muestra «+0».
- Wrapped y «Las que más haces/repites»: el nombre de la tarea es el de hoy (`liveTitles`), no el que guardó el `log`. La imagen de sueño muestra 🌙 noches temprano y 🦉 desvelos (`sleptLate`).
- Compartir graba desde la imagen en pantalla hasta el final (Juan, 2026-12-23): `record()` lo reproduce a `rate` (máximo 55 s). `video` se conserva al cambiar de imagen y se tira al cambiar de periodo o de nombres ocultos. Mientras graba, el lienzo se queda en 1080: cambiarle el tamaño rompe el video.
- Números ocultos del Wrapped = borrosos (`g.line` con una parte entre corchetes): se borronea siempre un «88» inventado, nunca el dato real. Se hace con `shadowBlur`, porque `ctx.filter` no existe en iPhone.
- Entrada (2026-12-23): «👀 Probar sin cuenta» va ARRIBA del formulario; antes quedaba fuera de la pantalla del celular y los testers llegan por un enlace. El aviso de que se puede perder va justo debajo.
- Varita del calendario (2026-12-24): `calPlan` es pura (qué va dónde) y `calAutoPlace` escribe. `r.calAuto` = la hora que puso la varita; si ya no es igual a `r.time`, la hora es de la persona y no se mueve. `r.calLen` = 15 min cuando el día va lleno y la tarea no tiene tiempos. La hora usual sale del cronómetro (`calUsualStarts`, 2 días o más). La duración es el promedio por DÍA, no por sesión. Si no cabe todo, usa de 7 a 24 h.
- Varita de metas (2026-12-24): `gaIdeas(kind)` propone y `gaWand` escribe. Racha viva = siguiente número que quepa (7, 30, récord, medalla); racha en cero = nunca pide racha, pide un día más que en el último periodo. No ofrece «sin…» de algo que nunca se registró: sería pagar por nada.
- Buscadores de tareas (2026-12-24): todos usan `taskMatches` (nombre, tags y notas, sin acentos). «Anidar en…» de la selección ya no es un `prompt`: muestra resultados. La tira de metas (`fillStrip`) pasa las abiertas que no están en la lista de abajo y, tachadas, las cumplidas hoy.
- Varita de metas, gemelas (Juan, 2026-12-24): `GA_TWIN` = pomodoros/trabajo y metas del día/días sin rojo. Con una abierta, la varita no pone la otra. A mano sí se puede, y las que ya existían se quedan.
- NOMBRE (2026-12-24): la app se llama **Stay Purple** (antes Stoa, antes Stoic). Repo y link: `Stay-Purple` (así, con mayúsculas: el link las distingue). La extensión es **Stay Purple Block**. Siguen con nombre viejo, a propósito: carpeta local `Stoic`, `stoic_data`, `stoic-push`, `STOIC_URL`, llaves `st_*` y caché `stoic-v*`. Lo estoico (medallas, personajes, Zenón y su Stoa) se queda.
- Logo (Juan, 2026-12-24): el ícono de la app es una stoa dorada sobre morado (`icons/logo.svg`); el de la pestaña del navegador es la pura stoa morada, sin fondo, como el nombre: «Stay» dorado, «Purple» morado. Junto al nombre va «la stoa del día» (`#day-stoa`, `STOA_PARTS`): solo las piezas ya ganadas, sin silueta gris ni texto (en la tarjeta le estorbaba). Cada tarea manda una pieza volando a su lugar (`stoaFly`); si el título no se ve, cae en una copia chiquita arriba. De piedra blanca; la última pieza solo llega con el día morado, y se pinta durante el minuto.
- Tareas a mano en Puntaje: el número puesto a mano se queda todo el día si es MAYOR que lo que marca la lista; si es igual o menor, vuelve solo a la lista (`manualHolds`). Un pomodoro o cronómetro ya no lo borra. Plan muestra el mismo número que Puntaje (`STATE.today`).
- Color (Juan, 2026-12-24): el acento es dorado porque no es el color de ningún día; botones y números siempre dorados. En un día morado (`body.purple-day`, `dayMood`) TODAS las superficies (fondo, tarjetas, barra, bordes) se tiñen parejo con las variables de color, con un resplandor lento detrás (`.glow`) y transición de 1.8 s, y se queda así mientras el día sea morado (Juan, 2026-12-26; antes era solo un minuto). El premio del momento son las lavandas (`purpleMoment`); el resplandor se mueve un minuto y luego se queda quieto (`body.calm`) para no gastar batería. Tocar «Hoy es un día morado» o la stoa COMPLETA lo repite (incompleta, abre las reglas como el resto del título). Si el día deja de ser morado (tarea nueva, destachar, medianoche) TODO vuelve con la misma transición: también «Stay», la stoa y la balanza. Lo nuevo que deba pintarse cuelga de variables en `body` (`--stay`, `--sa…--sd`, `--bl`, `--bo`, `--mood`), nunca de `isPurpleDay()` al dibujar. No dejar negros fijos encima del morado (se ven cuadros pegados), ni pintar una sola tarjeta (parece seleccionada), ni franjas metálicas. La balanza y su título también, cruzando los emojis con los dibujos `GIFT` y `TEMPLE`. Las lavandas caen cada vez que el día pasa a morado con la app abierta, y al tocar «Hoy es un día morado». El nombre es dorado; «Purple» late tres veces en morado, medio segundo cada una, al abrir y con cada tarea o pomodoro (`nameLit`, `body.beat`), y todo el nombre durante el minuto (`APP_NAME`).
- `sw.js` solo borra cachés `stoic-*`: el origen github.io lo comparten las otras apps de Juan.
- Wrapped, colores (Juan, 2026-12-24): nunca dos láminas seguidas del mismo color. Portada y resumen morados; «Mis días» en negro; «Construí N stoas» (días morados) en morado; el estoico en mármol claro. La stoa se arma pieza por pieza (`g.stoa`, con `STOA_GEO`).
- Al salir de la app todo se congela y sigue al volver (`holdStill`/`goOn`, 2026-12-24): lo que dure un rato en pantalla usa `awake()`, no `setTimeout`. Nombres recortados con `clip()`, nunca `.slice()`: partía emojis a la mitad.
- La stoa se vuelve a armar una vez y no se interrumpe (`_build`); cada toque solo suma lluvia.

## Dirección de la app (2026-12-24)
- La app vive en https://staypurple.dogstarapps.com/ (GitHub Pages con dominio propio; archivo `CNAME`, no borrarlo). El link viejo de github.io redirige solo.
- DNS en GoDaddy: CNAME `staypurple` → `fernando-contreras.github.io`. `acordia` y `loothound` son de otras apps: no tocar.
- La dirección está escrita en: `index.html` (og:url y og:image), `extension/config.js` (`STOIC_URL`) y Supabase Auth (Site URL y Redirect URLs).
- localStorage es por dirección: en la nueva hay que volver a entrar, reinstalar el ícono y prender los avisos.
- Día morado en modo claro (Juan, 2026-12-24): es el MISMO que en oscuro (fondo y tarjetas morado oscuro, letras claras). El lila pálido casi no se notaba.
- Manita bajo el nombre (`title-hint`): a los nuevos (menos de 7 días en el historial) les dice que ahí están idioma, modo claro y reglas, hagan o salten el tutorial. Se va al tocar el nombre una vez.
- En inglés, «racha» es **streak**, nunca «run».
- Inglés, correcciones de una tester nativa (2026-12-24): en botones «View», no «See»; «at a glance», no «in 1 minute».
- Calendario de Diario (Juan, 2026-12-25): junto al 📓 sale la stoa de cada día, con la misma regla que la del título (`stoaOf`): morado = completa y morada (aunque se llegue desde 85% por la medalla 🏅 o por vacación); lo demás, las piezas que tocan según hechas/total.

### Zona horaria (2026-12-25)
- Una sola zona por cuenta, con el momento en que se eligió (`st_tz` + `st_tz_at`; viajan en `today._tz` y `today._tzAt`). Gana la elección más reciente. 1 = nadie eligió (es la del aparato), 2 = elegida antes de guardar el momento.
- Todo día nuevo debe llevar la zona (`stampTZ`). Antes nacía sin ella y un aparato recién iniciado caía en Cancún. Sin zona guardada se usa la del aparato, nunca Cancún.
- Si la zona se corrige y el día en mano queda en «mañana», `reopenDay` reabre el día cerrado (copia completa en `st_day_closed`, o el historial) y le suma lo registrado después. Nunca volver a escribir `today._date=tk` sobre un día de fecha futura sin pasar por ahí: borraba el día completo.
- Al recibir un día más nuevo de otro aparato, de lo local solo pasan los ajustes: antes se colaban 🍅 y vacación de ayer.
- `tzMismatch` pregunta en la barra de arriba; nunca cambia la zona solo.
- Metas cumplidas (Juan, 2026-12-25): tachadas en la lista solo el día en que se cumplen; al siguiente pasan a «Terminadas». `goalsOf` las sigue contando hasta que acaba su plazo (contadores 3/8).
- Varita de metas, más tiempo que la semana pasada (Juan, 2026-12-25): solo semanal. `gaWeekHours` = horas de los últimos 7 días (sin hoy; `auto.w7`); si fueron menos de 30 min, el promedio por semana de las últimas 4. Pide 2 días con tiempo como mínimo. Cada tarea 🏁 que se repite tiene su idea (+10%, a la media hora de arriba); de las demás, solo la de más tiempo. Las 🏁 se alternan con los hábitos. `auto.w0` guarda ese número para enseñarlo en la meta.
- Cronómetro en la pantalla bloqueada (`clockNoteOn/Off`): al salir de la app en un teléfono con 🔔 prendida, una notificación dice cuánto llevaba. No avanza (una página web no puede); se quita al volver.
- Portada (`#splash`, dentro de `#root`): sale desde el primer instante y el primer `render()` la quita. Las de `icons/splash/` son las de arranque del iPhone, una por tamaño de pantalla; si cambia el logo o el nombre, hay que rehacerlas.
- Destello (Juan, 2026-12-26): con cada tarea o pomodoro las orillas brillan en morado un segundo (`purpleFlash`), además del parpadeo de «Purple». Toda la app morada es solo para el día morado.
- Fecha y hora en Android (Jo, 2026-12-27): la ventana del sistema corta sus botones con letra grande. Ahí `ip('date')` e `ip('time')` abren la nuestra (`openPick`); en iPhone y compu sigue la del sistema. Crear siempre estos campos con `ip()`.
- Medalla Virtud 200 es 💎 (antes 🏛️; Juan, 2026-12-27): se confundía con las stoas del calendario. La 🏛️ es solo para la stoa del día.
- Recompensas, cómo se miden (Jo, 2026-12-27): Veces, Cantidad (`r.unit`, solo cambia el nombre: tazas, cucharadas) o Minutos (`r.byMinutes`). Con registros no se puede pasar entre minutos y número: recalculaba el historial. Preguntar siempre `timedReward(id)`, no suponer que 🌐 son minutos. Estimulantes es ☕ (antes 💊).
- Error 400 al guardar (Jo, 2026-12-27): medio emoji en un ícono hace que Postgres rechace todo. Lo que va a la nube pasa por `cloudText()`; para recortar texto, `clip()`, nunca `slice()`.
- Las tres recompensas originales también se quitan (`r.off`, vuelven con ↩). Puede no existir ninguna de ellas: `rewardById()` da null, `rewardAny()` da el nombre aunque esté quitada. Nada en Estadísticas, reglas o tours debe nombrar 🌐/💦/☕ fijo: usar `rewardAmt()`, `rewardAmtTxt()` y la lista. Ícono: si escriben el nuevo junto al viejo, gana el nuevo.
- Supabase (2026-12-26): la bitácora de pg_cron (cron.job_run_details) crecía 1 MB al día sin borrarse. Con permiso de Juan se borró lo de más de 7 días y quedó la tarea nocturna limpiar-bitacora-cron (ver supabase/push.sql). Los respaldos diarios (stoic_backups) no se borran nunca.
- **Práctica del tutorial** (2026-12-26): mientras `PRAC` existe, `STATE` es una copia y lo real espera en `PRAC.real`. `S.set` no escribe las llaves de `PRAC_KEYS` y `SB` no sube, no baja ni respalda. Si agregas una parte nueva de datos a `STATE` o un guardado directo con `localStorage`/`SB`, súmalo a `PRAC_PARTS`/`PRAC_KEYS`. Se entra con `pracIn` y se sale con `pracOut`.
- Juan no quiere botón de «empezar de cero» (2026-12-26).
- Latido (Juan, 2026-12-27): «Purple» y las orillas laten DOS veces, juntos, como un corazón (pum-pum). Ya no son tres. Se le dice latido, no parpadeo. Lento y suave: rápido y fuerte «parece rave». Vibra con el latido (`hapticTap`): Android con `navigator.vibrate`; iPhone con un interruptor invisible, truco no oficial; Juan confirmó que funciona en su iPhone.
- El latido va al mismo tiempo que la pieza que vuela a la stoa, no después; entre un latido y otro, 0.36 s (Juan, 2026-12-27).
- Vibra también en: lluvia de lavandas (goteo), balanza (toque, cada pieza al caer, los dos anillos del centro), medalla y meta cumplida (`hapticBeat`), cambiar de imagen y video listo en el Wrapped, y al levantar una tarea del calendario. No poner en cada botón: pierde chiste.
- Metas (del día o largas) vibran con 3 pares de latidos, `hapticBeat(3)`. Tachar dentro de una ventana dispara la stoa, el latido y las tarjetas en ese momento (`_tickFx`), no al cerrarla.
- Metas: una sola varita para las tres listas (`gaWand`), arriba; escoge semana, trimestre o año al azar. Día morado: en Plan dice «Ya hiciste todo lo de hoy» (o «Con esto basta» si quedan tareas) y 🎁 lleva a Recompensas.
- Avisos: el botón vive en la ventana del título. `pushByDefault()` pregunta una sola vez, en el primer toque con sesión iniciada (nunca durante el tutorial ni sobre una ventana); si dicen que no, un aviso explica dónde cambiarlo. `st_push_off` = los apagó a mano.
- Las metas automáticas llevan 🤖 en vez de cuadrito (Juan lo prefiere a AUTO). Falta que escoja otro emoji para el cuadrante 3.
- Tienda 🛍️ (2026-12-27, `renderShopModal`, botón en Puntaje): `planner.wants` (antojos), `planner.ices` (hielos), `planner.goods` + `planner.look` (lluvia, stoa, sonido). Comprar NO toca el puntaje de ningún día ni las gráficas: solo baja `vacTotal` (lo que hay para gastar, también para vacaciones). Precios según `shopDay()`.
- Hielo: salva una sola racha buena en el primer día cerrado que la rompería, aunque ese día no se haya registrado. El día usado se calcula (`iceDays`), no se guarda: si se corrige el día, el hielo regresa. No hay para rachas «sin…».
- El hielo cuesta 100 por día de racha (`ICE_PER_DAY`): a 1,000 la vacación salía mucho más barata.


## Sueño por horas (2026-12-27, idea de Jo)
- Me dormí, Desperté y Horas dormidas: con dos sale la tercera (`sleepCalc`). Solo la duración sigue valiendo y es lo único que da puntos.
- Se guarda `bedAt`/`wakeAt` ('HH:MM') en `today.sleep` y en el historial, solo si se dieron. La noche cuenta para el día en que despiertas.
- 🌙 guarda `planner.bed {at}` (cruza la medianoche y los aparatos); ☀️ la usa. Menos de 15 min: no anota. Si el día ya tiene sueño: se suma a la siesta. También es siesta si 🌙 se tocó entre 7 a.m. y 7 p.m. y duró hasta 5 h (`NAP_MAX`); más largo es la noche de quien duerme de día. Si se olvidó ☀️, la hora queda puesta en el campo hasta 36 h.
- Temprano (antes de 23:00) y tarde (después de 01:00) se marcan solos al dar la hora; se cambian en la tarjeta (`planner.sleepCfg`). Nunca se usa el promedio de la persona: premiaría dormirse a las 2:30 a quien se duerme a las 3. Los días pasados no se vuelven a marcar.
- Falta (cuando haya ~2 semanas de horas): hora promedio en Estadísticas y meta «duérmete antes de…».
- Un solo total (Juan, 2026-12-27): `pointsHeld()` = todos los días + hoy − lo gastado. Es el número de la Tienda y el de «Tus puntos» en Estadísticas. El mes solo dice cuánto se ganó ese mes; las gráficas no llevan compras.
- Tareas que se cuentan: `countTo`, `countUnit`, `tally` (`tallySet`, `tallyEl`). Al llegar se tacha sola; pasarse no da puntos (a propósito).


## Dos pestañas del mismo navegador (2026-12-27)
- Comparten `localStorage`, también `st_sync_base`. Una pestaña leía la nota que acababa de escribir la otra, creía que su copia vieja era lo nuevo y la subía encima: se perdían tareas y cambios. Ahora cada pestaña guarda su nota en memoria (`_baseTxt`) y, al guardar, deja en el disco sus datos junto con SU nota (`keepSyncBase`, `storeSyncBase`). Si la nota ya no está en el disco (cerrar sesión, borrar todo), tampoco vale la de memoria.
- Se probó con un Supabase falso y dos pestañas del MISMO origen; con `localhost` y `127.0.0.1` este error no se ve.

## Subtareas terminan a su madre (2026-12-27)
- `parentFollows`: madre que se repite = al acabar las que tocan hoy o están atrasadas; madre que no se repite = al acabar todas. Tachar a la madre nunca tacha a las hijas (la usa Juan como bono).

## Ciudad: se probó y se quitó (2026-12-27)
- Hubo una plana (e55f4d4) y una en 3D (7fac98a). A Juan no le gustó ninguna. No volver a ponerla sin modelos hechos por un artista.

## Círculo de amigos (2026-12-27, idea de Jo)
- **Prendido el 2026-12-27**: `circle.sql` aplicado y `circle-push` desplegada en el proyecto (falta ver un aviso real en un celular).
- Porras (2026-12-28): se pueden mandar varias al mismo amigo; cada emoji avisa una vez al día (quitarlo deja `off`, para no avisar dos veces). Lo que llegó sin verlo sale en pantalla al abrir o volver (`Circle.news`, `st_circle_seen`).
- La cuota de Supabase es de toda la organización: la comparte otro proyecto.
- Para volver a montarlo: correr `supabase/circle.sql` en el SQL Editor (tablas y permisos) y subir la función `circle-push` (avisos; usa los mismos secretos que `stoic-push`). Sin el SQL la app recibe 404 y no muestra nada; sin la función todo sirve menos los avisos.
- Nadie lee las tablas directo: solo las funciones `circle_*`, que sacan quién pregunta de la sesión. Nunca mandar nombres de tareas, recompensas ni diario.
- Racha escrita a mano: ese día su contraria (con/sin, temprano/tarde) se ve en 0, solo en pantalla (`opposite` en `renderStreaks`); no mueve puntos. Borrar el número regresa la real.
- La racha 🔥 del círculo = días seguidos en verde o morado (`colorRuns.green` + hoy); la vacación se salta. Se escribe con palabras, no solo «🔥 10»: Juan no sabía qué era.
- Antes de entrar se dice que todos ven a todos y que cualquiera puede invitar (`cir-see`, `cir-private`, `cir-link`).
- Medallas en el círculo (Juan, 2026-12-29): en la misma línea del nombre, antes del 10/34; en celular no salen (2026-12-30). Se comparten cuántas por nivel (`circle_members.medals`, `p_medals`), nunca de qué, y sin contar las de «sin…». El puntito es el color del día, no «en línea» (Juan prefirió dejarlo así).
- La invitación pregunta «Want to be my accountability buddy?» / «¿Quieres ser mi cómplice de hábitos?» (Juan, 2026-12-29). «Cómplice» sirve para cualquier persona; no traducir como «compañero de responsabilidad».
- La stoa de cada quien va después del 10/34 (Juan, 2026-12-29), con `stoaOf`: sale de color, hechas y total, que ya se compartían. Vacía no pinta nada, pero guarda su lugar.
- Un día en rojo todavía en curso se comparte gris (`none`), a propósito: sin pena ni competencia. Un círculo por persona, 8 máximo.
- Las cuentas borradas se llevan lo suyo solas (`on delete cascade`).

## Metas: fecha y promedios (2026-12-27)
- Toda meta abierta dice solo «⏳ quedan N días» (`goal-ends`). Sin fechas: Juan, «es demasiado texto».
- Promedios de dormir temprano/tarde: se guardan en % pero se dicen en noches (`gaIsPct`, `gaPctNights`). Mientras corre la ventana de una meta con `auto.r`, la barra son los días: llena y sin cerrar parecía descompuesta.

## Dosis con hora (2026-12-28)
- `times` en una tarea que se cuenta: una hora por vez (hasta 12). `r.time` siempre es la de la siguiente que falta (`doseSync`), así lista, calendario y avisos la siguen solos.
- La hora de la tarea es la primera (no hay otra casilla; ✕ = solo una hora; las viejas con una hora ofrecen «Repartir»): `spreadHours` reparte las demás parejas hasta una hora antes de «temprano» (`sleepCfg`). El ✏️ las abre una por una. Las ya guardadas no cambian hasta que muevas la primera o el número (2026-12-30).
- El cuadrito suma de una en una (hasta 30); con cuentas grandes (pasos) termina la tarea.
- «Cada hora» ya no se ofrece al crear; las tareas que ya lo usan siguen igual y se pueden editar.
- `stoic-push` (`hoursOf`) avisa cada hora de `times` que falte, aunque la anterior no se haya marcado.
- Dormir: menos de 10 min no se anota; de noche, entre 10 y 30 min cuenta como siesta.

## Reiniciar y la nube (2026-12-28, le paso a Jo)
- «Reiniciar» se anota en `planner._wiped` («hora|cuenta»). La nube puede encogerse por eso, y el otro aparato suelta lo de antes (`dropBeforeWipe`) y conserva lo creado despues. Antes el seguro `would-shrink` detenia la subida para siempre.
- Un invitado que reinicia NO lleva la marca: si no, al entrar vaciaria su cuenta.
- Restaurar un respaldo o un archivo conserva la marca que ya habia. Si se pierde, la nube borraria lo restaurado.
- El dia del reinicio no hay respaldo automatico (`wipedToday`): taparia el bueno de ese dia.

## Trabajo por horas y pantallas más compactas (2026-12-28)
- Sin botón ▶/⏹ (Juan, 2026-12-29: repetía el ⏱ de las tareas). «Empecé» guarda `planner.workOn {at}` (se escribe en un aparato y se cierra en otro); más de 14 h (`WORK_MAX`) = se olvidó y no cuenta. Las dos horas pasan por `workClose` → `workAdd`; la entrada lleva `from`/`to`.
- `workClose` descuenta el tiempo cronometrado con 👔💼 en ese tramo, porque ya viene en `work.auto`.
- `durBox` = caja que muestra y cambia una duración, sin botón Guardar. En Dormí, «8» son 8 horas.
- `parseDur` acepta espacios, mayúsculas, coma y 7:15.
- Juan pide la app simple: nada de párrafos de ayuda en las tarjetas; eso vive en Reglas y tutorial.
- «Despierto» no se guarda: es cama menos dormido (`awakeOf`). ☀️ descuenta 10 min solo (`FALL_ASLEEP`); las siestas no.
- Textos (2026-12-29): una frase por nota, casi siempre menos de 75 letras; el detalle va en Reglas. Los avisos de borrar o reemplazar datos sí dicen todo lo que se pierde.
- Tareas que se cuentan hasta 30: sin − ni + (el cuadrito suma, el número se toca para corregir). Con más de 30 siguen − y +.
- Trabajo sin contar doble (2026-12-29): los tramos escritos guardan `a`/`b` (ms) en `work.ents`. `workClose` descuenta lo ya cronometrado o ya escrito; `workAutoMin` descuenta el cronómetro que se paró después de escribir el tramo. Si todo ya estaba, dice «Ya estaba contado».
- Día morado: suena `SFX.purple` (desde `purpleMoment`); espera a que acabe el sonido de la bandera o medalla (`_sndTill`).
- Barra de pestañas en compu: cápsula flotante (`top:10px`) con un desvanecido detrás, sin banda. En cel sigue abajo.
- Calendario del día: la dosis que sigue es el bloque normal; las demás horas de `times` salen tenues, también en días por venir.

## 💭 Algún día (2026-12-30)
- Tarea sin fecha = `due:SOMEDAY` ('9999-12-31'): no cuenta, no se atrasa, no avisa y solo sale en Todos. Para mostrarla usa `sayDue`/`fmtShort`.
- Al dejar una principal para algún día, se van con ella las subtareas abiertas con su misma fecha o atrasadas (con Deshacer); las que tienen su propio día lo conservan, y las que se repiten también. Lo que se repite siempre tiene fecha.

- Estadísticas (2026-12-30): promedio, últimos 7, mediana, peor día y días en positivo salen solo de días terminados (`shut`), ordenados por fecha; hoy no cuenta. El mejor día sí puede ser hoy.
- Fechas de las tareas: `sayDue` dice hoy, mañana, ayer o «lun 28 de dic», no 2026-12-28.
- «Lo que más te pagaría»: una línea por consejo.

- ⏹ en el cronómetro = palomear la tarea (Juan, 2026-12-30): se completa, se repita o no; las que se cuentan suman una. «Deshacer» en el aviso. Prender otro cronómetro solo guarda el tiempo del anterior. Más de 12 h no tacha.
- Tareas de minutos (Juan, 2026-12-31): `minTo` (aparte de `countTo`). Los minutos no se guardan: `minSecs` los lee de `timeLog` + el reloj andando. `minTick` (cada segundo) la tacha al llegar y el reloj sigue; ahí ⏹ y cambiar de cronómetro solo guardan. También en la edición en serie (las que cuentan otra cosa se saltan). Deshacer pone `minSkip` (hoy ya no se tacha sola). Un rato de más de 12 h no cuenta; un reloj prendido desde otro día con la app cerrada no tacha solo.
- Todo lo que palomea suena (`tick`): lista, cuadrícula, cuadrantes, ⏹, varias a la vez y sumar en las que se cuentan. Desmarcar no.
- El pomodoro va igual en cel y compu. Se probó de un renglón en cel y a Juan no le gustó (2026-12-30): ya se dobla con «Recordatorios · Pomodoro».
- Círculo: `circle_days.flag` = 🏁 del día terminadas (`p_flag`); encendida o apagada antes del 10/34. null (app sin recargar) no pinta nada. En cel (≤480px) no salen las medallas: no caben todas y la 🏁 importa más (Juan).
- El círculo va primero en Estadísticas si ya estás en uno (Juan no lo encontraba, 2026-12-30); la invitación a crear uno sigue debajo de «Tus puntos».
- Los botones flotantes ⏱ y 🍅 usan `goClock(id)`: cierra el calendario, va a Plan, abre lo doblado y brinca al reloj (sin desplazamiento suave: un redibujado lo dejaba a medias).
- `somedayPick`: una pregunta por semana como mucho, y la misma tarea no antes de 90 días (`r.smAt`, `planner.smDay`).

## Guardar en el día de ahora (2027-01-02)
- La nube puede cambiar `STATE.today` por otro objeto mientras alguien escribe. Un botón o casilla nunca guarda en la copia con que se dibujó: pide `STATE.today` al momento (en sueño, `fresh()`). Así se perdían las horas de dormir.
