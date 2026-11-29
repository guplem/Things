// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get helloWorld => '¡Hola Mundo!';

  @override
  String get appName => 'Things - Gestor de tiempo';

  @override
  String loading(Object name) {
    return 'Cargando $name...';
  }

  @override
  String get welcome => '¡Bienvenido a Things!';

  @override
  String get signInRequest => 'Por favor, inicia sesión para continuar.';

  @override
  String get registerRequest => 'Por favor, crea una cuenta para continuar';

  @override
  String get bySigningInYouAgreeToOur => 'Al iniciar sesión, aceptas nuestros';

  @override
  String get termsAndConditions => 'Términos y condiciones';

  @override
  String get personalInstanceNotice =>
      'Esta es una instancia personal, sin garantías. Sus administradores pueden leer los datos que guardes aquí, y esos datos se pueden perder en cualquier momento.';

  @override
  String get runYourOwnInstance => 'Crea tu propia instancia';

  @override
  String secondsShort(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 's', one: 's');
    return '$_temp0';
  }

  @override
  String minuteShort(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'mins', one: 'min');
    return '$_temp0';
  }

  @override
  String hoursShort(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'hs', one: 'h');
    return '$_temp0';
  }

  @override
  String get requiredThings => 'Cosas requeridas';

  @override
  String get dependantThings => 'Cosas dependientes';

  @override
  String get addRequirement => 'Agregar un requisito para esta Cosa';

  @override
  String get setAsDependency => 'Establecer esta Cosa como dependencia de otra Cosa';

  @override
  String thingNotFound(Object thingId) {
    return 'Cosa $thingId no encontrada';
  }

  @override
  String get missingDependencyExplanation =>
      'Esta dependencia ha sido eliminada o ya no tienes acceso a ella. Considera eliminarla para mantener tus dependencias actualizadas.';

  @override
  String get duration => 'Duración';

  @override
  String get save => 'Guardar';

  @override
  String saveTheFem(Object name) {
    return 'Guardar la $name';
  }

  @override
  String saveTheMasc(Object name) {
    return 'Guardar el $name';
  }

  @override
  String saveSomething(Object name) {
    return 'Guardar $name';
  }

  @override
  String selectTheFem(Object name) {
    return 'Seleccionar la $name';
  }

  @override
  String selectTheMasc(Object name) {
    return 'Seleccionar el $name';
  }

  @override
  String selectAFem(Object name) {
    return 'Seleccionar una $name';
  }

  @override
  String selectAMasc(Object name) {
    return 'Seleccionar un $name';
  }

  @override
  String selectSomething(Object name) {
    return 'Seleccionar $name';
  }

  @override
  String get select => 'Seleccionar';

  @override
  String group(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Grupos', one: 'Grupo');
    return '$_temp0';
  }

  @override
  String get name => 'Nombre';

  @override
  String get description => 'Descripción';

  @override
  String createNewFem(Object name) {
    return 'Crear nueva $name';
  }

  @override
  String createNewMasc(Object name) {
    return 'Crear nuevo $name';
  }

  @override
  String get details => 'Detalles';

  @override
  String get groupSelection => 'Selección de grupo';

  @override
  String get switchGroup => 'Cambiar de grupo';

  @override
  String somethingWentWrongWith(Object explanation) {
    return 'Algo salió mal con $explanation';
  }

  @override
  String get error => 'Error';

  @override
  String member(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Miembros', one: 'Miembro');
    return '$_temp0';
  }

  @override
  String noSomethingExist(Object name) {
    return 'No existe $name';
  }

  @override
  String noSomethingHaveBeenCreated(Object name) {
    return 'No se han creado $name';
  }

  @override
  String get withoutName => 'Sin nombre';

  @override
  String get withoutDescription => 'Sin descripción';

  @override
  String get or => 'o';

  @override
  String get and => 'y';

  @override
  String get nor => 'ni';

  @override
  String thing(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Cosas', one: 'Cosa');
    return '$_temp0';
  }

  @override
  String addSomethingToTheGroup(Object groupName, Object something) {
    return 'Añadir $something al grupo $groupName';
  }

  @override
  String user(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Usuarios', one: 'Usuario');
    return '$_temp0';
  }

  @override
  String removalOfUserFromAGroupConfirmation(Object groupName, Object userName) {
    return '¿Estás seguro de que quieres eliminar $userName del grupo $groupName?';
  }

  @override
  String get yes => 'Sí';

  @override
  String get no => 'No';

  @override
  String get accept => 'Aceptar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get undo => 'Deshacer';

  @override
  String get redo => 'Rehacer';

  @override
  String get reject => 'Rechazar';

  @override
  String get active => 'Ahora';

  @override
  String get start => 'Comenzar';

  @override
  String get stop => 'Detener';

  @override
  String getARandomMasc(Object name) {
    return 'Obtener un $name aleatorio';
  }

  @override
  String getARandomFem(Object name) {
    return 'Obtener una $name aleatoria';
  }

  @override
  String get loggedIn => 'Autenticado';

  @override
  String newFem(Object name) {
    return 'Nueva $name';
  }

  @override
  String newMasc(Object name) {
    return 'Nuevo $name';
  }

  @override
  String get appSlogan => '¿Qué toca ahora?';

  @override
  String get activeThing => 'Cosa activa';

  @override
  String get getNewActiveThing => '¿Qué toca ahora?';

  @override
  String get getNewActiveThingExplanation => 'Obtén una Cosa recomendada para hacer ahora mismo';

  @override
  String dependency(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Dependencias', one: 'Dependencia');
    return '$_temp0';
  }

  @override
  String requirement(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Requisitos', one: 'Requisito');
    return '$_temp0';
  }

  @override
  String importance(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Importancias', one: 'Importancia');
    return '$_temp0';
  }

  @override
  String setAnImportanceLevelFor(Object name) {
    return 'Establecer un nivel de importancia para $name';
  }

  @override
  String get settings => 'Configuración';

  @override
  String get aesthetics => 'Estética';

  @override
  String toggleSomething(Object name) {
    return 'Alternar $name';
  }

  @override
  String get brightness => 'Brillo';

  @override
  String switchToSomething(Object name) {
    return 'Cambiar a $name';
  }

  @override
  String get material => 'Material';

  @override
  String get change => 'Cambiar';

  @override
  String get main => 'Principal';

  @override
  String get color => 'Color';

  @override
  String get version => 'Versión';

  @override
  String get preferences => 'Preferencias';

  @override
  String get use24hourFormat => 'Usar formato de 24 horas';

  @override
  String noSomethingHasBeenSelectedMasc(Object name) {
    return 'No se ha seleccionado ningún $name';
  }

  @override
  String noSomethingHasBeenSelectedFem(Object name) {
    return 'No se ha seleccionado ninguna $name';
  }

  @override
  String get whoAreYouMissing => '¿Quién falta?';

  @override
  String get invalid => 'Inválido';

  @override
  String get markAsCompleted => 'Marcar como completado';

  @override
  String get completedOn => 'Completado el';

  @override
  String get setAsActiveThing => 'Establecer como Cosa para hacer';

  @override
  String get doYouWantToSetAsActiveThing => '¿Quieres establecer esta Cosa como la Cosa para hacer ahora?';

  @override
  String requiredDependencies(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Dependencias requeridas', one: 'Dependencia requerida');
    return '$_temp0';
  }

  @override
  String get trash => 'Papelera';

  @override
  String get restore => 'Restaurar';

  @override
  String get delete => 'Eliminar';

  @override
  String get tools => 'Herramientas';

  @override
  String get unauthorized => 'Sin autorización';

  @override
  String get unauthorizedExplanation =>
      '¡Vaya! No tienes permiso para interactuar con este recurso. Por favor, ponte en contacto con los administradores o intenta iniciar sesión con una cuenta diferente.';

  @override
  String get loginSuccessful => 'Inicio de sesión con exitoso';

  @override
  String get pageNotFound =>
      '¡Oh oh! Esta página parece haberse desvanecido. Puede que haya sido abducida por extraterrestres o puede que se haya perdido en el camino de vuelta del almuerzo. En cualquier caso, ahora no está aquí. (error 404)';

  @override
  String get goBackHome => 'Volver al inicio';

  @override
  String get logoutSuccessful => 'Sessión cerrada con éxito';

  @override
  String get saveChanges => 'Guardar cambios';

  @override
  String get saveChangesExitWarning => 'Hay cambios sin guardar. ¿Deseas guardarlos antes de salir?';

  @override
  String get exitWithoutSaving => 'Salir sin guardar';

  @override
  String deleteWarning(Object name) {
    return '¿Está seguro de que quieres eliminar $name?';
  }

  @override
  String get warning => 'Atención';

  @override
  String deletePermanentlyWarning(Object name) {
    return '¿Estás seguro de que quieres eliminar permanentemente $name?';
  }

  @override
  String get deletePermanently => 'Eliminar permanentemente';

  @override
  String get deleteAccountConfirmTitle => '¿Eliminar tu cuenta?';

  @override
  String get deleteAccountConfirmMessage =>
      'Esto elimina tu cuenta de forma permanente y cierra tu sesión. Perderás el acceso a todas tus Cosas. Esta acción no se puede deshacer.';

  @override
  String get deleteAccountConfirmButton => 'Eliminar mi cuenta';

  @override
  String get noThingsInTrash => 'No hay Cosas en la papelera';

  @override
  String get remove => 'Quitar';

  @override
  String thisHasBeenDeleted(Object name) {
    return 'Este recurso ha sido eliminado';
  }

  @override
  String get proceed => 'Proceder';

  @override
  String get understood => 'Entendido';

  @override
  String get goBack => 'Retroceder';

  @override
  String get open => 'Open';

  @override
  String get close => 'Close';

  @override
  String searchSomething(Object name) {
    return 'Busca $name';
  }

  @override
  String get search => 'Buscar';

  @override
  String get other => 'Otro';

  @override
  String get thingStatusRejectionTitle => 'Esta Cosa ya no es requerida';

  @override
  String get thingStatusRejectionExplanation => 'Marcar como completado o eliminar';

  @override
  String get time => 'Tiempo';

  @override
  String get thingNeedsRejectionTitle => 'Hay una necesidad no cubierta';

  @override
  String get thingNeedsRejectionExplanation => 'Añadir una necesidad para esta Cosa';

  @override
  String get thingDependencyRejectionTitle => 'Otra Cosa se debe completar antes';

  @override
  String get thingDependencyRejectionExplanation => 'Añadir un requisito para esta Cosa';

  @override
  String get thingTimeRejectionTitle => 'No hay suficiente tiempo';

  @override
  String get thingTimeRejectionExplanation => 'Seleccionar el tiempo necesario para completar esta Cosa';

  @override
  String get thingTimeRejectionSelected => '¿Cuánto tiempo requiere esta Cosa?';

  @override
  String propertiesOfSomethingSomething(Object name) {
    return 'Propiedades de $name';
  }

  @override
  String get thingImportanceRejectionTitle => 'No es tan importante';

  @override
  String get thingImportanceRejectionExplanation => 'Establecer la importancia de esta Cosa';

  @override
  String get getANewActiveThing => 'Obtén una nueva Cosa para hacer';

  @override
  String get rejectWarningWithoutUpdate =>
      'Si no hay modificaciones para hacer a esta Cosa, deberías poder completarla.\nSi estás seguro de que quieres rechazarla, haz clic en el botón de abajo.';

  @override
  String get stats => 'Estadísticas';

  @override
  String importanceMaxFem(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Críticas', one: 'Crítica');
    return '$_temp0';
  }

  @override
  String importanceMaxMasc(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Críticos', one: 'Crítico');
    return '$_temp0';
  }

  @override
  String importanceMidFem(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Obligatorias', one: 'Obligatoria');
    return '$_temp0';
  }

  @override
  String importanceMidMasc(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Obligatorios', one: 'Obligatorio');
    return '$_temp0';
  }

  @override
  String importanceMinFem(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Deseables', one: 'Deseable');
    return '$_temp0';
  }

  @override
  String importanceMinMasc(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Deseables', one: 'Deseable');
    return '$_temp0';
  }

  @override
  String importanceNoneFem(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Negligibles', one: 'Negligible');
    return '$_temp0';
  }

  @override
  String importanceNoneMasc(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Negligibles', one: 'Negligible');
    return '$_temp0';
  }

  @override
  String get importanceMaxExplanation => 'Debe Hacerse. No hacerlo puede resultar en consecuencias graves.';

  @override
  String get importanceMidExplanation => 'Debería Hacerse. Es necesario y requerido.';

  @override
  String get importanceMinExplanation => 'Podría Hacerse. Se pretende hacer, pero no es esencial.';

  @override
  String get importanceNoneExplanation => 'No Hará Daño. Puede ser eliminado sin ningún efecto notable.';

  @override
  String get sessionRemainingTime => 'Tiempo restante de la sesión';

  @override
  String get sessionEndTimeQuestion => '¿Hasta cuándo estás libre?';

  @override
  String get done => 'Hecho';

  @override
  String get edit => 'Editar';

  @override
  String get cloudConnected => 'Conectado a la nube';

  @override
  String get cloudDisconnected => 'Sin conexión a internet';

  @override
  String get noThingToActivateFound => 'Ninguna Cosa se puede hacer ahora';

  @override
  String get noThingToActivateFoundExplanation =>
      'No hay ninguna Cosa que se pueda hacer ahora mismo.\nPuedes crear una nueva Cosa o actualizar la configuración de tu sesión.\n\nSi tu sesión está correctamente configurada, puedes tomarte un descanso 😉';

  @override
  String thingsHeldBackByUnmetNeeds(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Cosas esperan', one: '1 Cosa espera');
    String _temp1 = intl.Intl.pluralLogic(count, locale: localeName, other: 'estén disponibles', one: 'esté disponible');
    return '$_temp0 una necesidad que no está cubierta. Vuelve a marcar tus necesidades cubiertas para que $_temp1.';
  }

  @override
  String get refresh => 'Actualizar';

  @override
  String get newActiveThingRecommended => 'Nueva Cosa activa recomendada';

  @override
  String get newActiveThingRecommendedDescription => '¿Hay una Cosa diferente recomendada para este momento. ¿Quieres cambiar tu Cosa activa?';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado';

  @override
  String get copiedToClipboard => 'Copiado al portapapeles';

  @override
  String get paste => 'Pegar';

  @override
  String get pasteHere => 'Pegar aquí';

  @override
  String get cut => 'Cortar';

  @override
  String get cutToClipboard => 'Cortado al portapapeles';

  @override
  String get duplicate => 'Duplicar';

  @override
  String duplicateSomething(Object name) {
    return 'Duplicar $name';
  }

  @override
  String get circularDependenciesHaveBeenCreated =>
      'Se han creado dependencias circulares. Esto significa que una Cosa depende de sí misma. Por favor, elimina las dependencias circulares.';

  @override
  String get startDate => 'Fecha de inicio';

  @override
  String get session => 'Sesión';

  @override
  String get schedule => 'Programación';

  @override
  String get selectStartDate => 'Seleccionar fecha de inicio';

  @override
  String get selectEndDate => 'Seleccionar fecha de finalización';

  @override
  String get endDate => 'Fecha de fin';

  @override
  String get setDate => 'Establecer fecha';

  @override
  String get selectStartTime => 'Seleccionar hora de inicio';

  @override
  String get selectEndTime => 'Seleccionar hora de finalización';

  @override
  String get abandonGroup => 'Abandonar grupo';

  @override
  String get about => 'Acerca de';

  @override
  String credits(String name) {
    return 'Hecho con ❤️ por $name';
  }

  @override
  String get canNotBeDoneNowTitle => 'No se puede hacer ahora';

  @override
  String get canNotBeDoneNowExplanation => 'Configurar un horario en el que se peuda completar';

  @override
  String get doIt => 'Hacer';

  @override
  String timesEvery(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Veces cada', one: 'Vez cada');
    return '$_temp0';
  }

  @override
  String timesPer(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Veces por', one: 'Vez por');
    return '$_temp0';
  }

  @override
  String timesIn(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Veces en', one: 'Vez en');
    return '$_temp0';
  }

  @override
  String get wait => 'Esperar';

  @override
  String get afterCompleting => 'Después de completar';

  @override
  String minute(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Minutos', one: 'Minuto');
    return '$_temp0';
  }

  @override
  String hour(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Horas', one: 'Hora');
    return '$_temp0';
  }

  @override
  String day(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Días', one: 'Día');
    return '$_temp0';
  }

  @override
  String week(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Semanas', one: 'Semana');
    return '$_temp0';
  }

  @override
  String month(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Meses', one: 'Mes');
    return '$_temp0';
  }

  @override
  String year(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Años', one: 'Año');
    return '$_temp0';
  }

  @override
  String get total => 'Total';

  @override
  String get anyTime => 'En cualquier momento';

  @override
  String times(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Veces', one: 'Vez');
    return '$_temp0';
  }

  @override
  String get frequency => 'Frecuencia';

  @override
  String get frequencyDescription => '¿Con qué frecuencia quieres que se recomiende esta Cosa?';

  @override
  String get scheduleThing => 'Horario';

  @override
  String get scheduleThingDescription => 'Configurar el horario en el que quieres hacer esta Cosa';

  @override
  String get addWeeklySchedule => 'Añadir franja horaria';

  @override
  String get tooMuchFrequencyTitle => 'Lo completé hace demasiado poco';

  @override
  String get tooMuchFrequencyExplanation => 'Seleccionar la frecuencia con la que quieres realizar esta Cosa';

  @override
  String get okay => 'Aceptar';

  @override
  String get update => 'Actualizar';

  @override
  String get getNewThingToDoTooltip => 'Obtener una nueva Cosa para hacer que se ajuste a la situación actual';

  @override
  String get thingHasBeenSetAsActiveLongTimeAgoExplanation => 'Esta Cosa se ha iniciado hace mucho tiempo';

  @override
  String get rejectConfirmationVersusUpdateThing =>
      '¿Estás seguro de que quieres rechazar la Cosa o prefieres intentar actualizar la Cosa activa con la configuración actual de la sesión?';

  @override
  String get shouldBeCompletedBefore => 'Debería completarse antes de';

  @override
  String get until => 'Hasta';

  @override
  String get deadline => 'Fecha límite';

  @override
  String get fullyFinished => 'Completamente terminado';

  @override
  String get fullyFinishedExplanation => 'La Cosa se ha copletado y no se debería volver a hacer';

  @override
  String get temporallyFinished => 'Temporalmente terminado';

  @override
  String get temporallyFinishedExplanation => 'La Cosa se ha completado por ahora, pero se debería volver a hacer en el futuro';

  @override
  String get ongoing => 'En curso';

  @override
  String get ongoingExplanation => 'La Cosa se ha empezado a ahcer pero no se ha terminado';

  @override
  String get notStarted => 'No iniciado';

  @override
  String get notStartedExplanation => 'La Cosa no se ha iniciado todavía';

  @override
  String get recurrent => 'Recurrente';

  @override
  String get waiting => 'Esperando';

  @override
  String get blocked => 'Bloqueado';

  @override
  String thingBlockedByStartDate(Object date) {
    return 'Empieza el $date';
  }

  @override
  String get thingBlockedByDeletion => 'Eliminada';

  @override
  String get thingBlockedBySchedule => 'No programada para ahora';

  @override
  String get thingBlockedByTime => 'No hay tiempo suficiente';

  @override
  String get thingBlockedByNextExecution => 'Esperando la próxima programación';

  @override
  String get thingBlockedByCompletion => 'Ya completada';

  @override
  String get thingBlockedByRecentRejection => 'Rechazada recientemente';

  @override
  String get thingBlockedByDependency => 'Esperando un requisito';

  @override
  String get quickThing => 'Cosa rápida';

  @override
  String get quickThingExplanation => 'Obtén una Cosa rápida para hacer ahora mismo';

  @override
  String get thingsThatCanBeDoneNow => 'Cosas que se pueden hacer ahora mismo';

  @override
  String get completionDates => 'Fechas de completado';

  @override
  String get add => 'Añadir';

  @override
  String completionsOf(Object date) {
    return 'Completados el $date';
  }

  @override
  String get selectCompletionTime => 'Seleccionar hora de completado';

  @override
  String preferredGroups(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Grupos preferidos', one: 'Grupo preferido');
    return '$_temp0';
  }

  @override
  String get doYouWantToGetANewActiveThing => '¿Quieres obtener una nueva Cosa para hacer?';

  @override
  String ofCalendar(Object timePeriod) {
    return '$timePeriod de calendario';
  }

  @override
  String mustBeGreaterThan(Object min) {
    return 'Debe ser mayor que $min';
  }

  @override
  String get filtersAndStats => 'Filtros y estadísticas';

  @override
  String get list => 'Llista';

  @override
  String get calendar => 'Calendario';

  @override
  String get calendarConfiguration => 'Configuración del calendario';

  @override
  String get calendarConfigurationDescription => 'Selecciona el horario en el que estarás disponible para hacer Cosas';

  @override
  String get today => 'Hoy';

  @override
  String get tomorrow => 'Mañana';

  @override
  String get timeUntilAutomaticDeletionOfFinalizedThings => 'Enviar a la papelera las Cosas finalizadas después de';

  @override
  String get timeUntilPermanentDeletionOfDeletedThings => 'Eliminar permanentemente las Cosas después de';

  @override
  String need(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Necesidades', one: 'Necesidad');
    return '$_temp0';
  }

  @override
  String get needsLongDescription =>
      'Las necesidades son los elementos que se requieren para hacer una Cosa.\nPueden ser objetos, personas, lugares, condiciones climáticas, etc.';

  @override
  String get needsDescription => '¿Qué necesitas para hacer esta Cosa?';

  @override
  String get addNeed => 'Añadir una necesidad';

  @override
  String get noNeedsInGroup => 'No hay necesidades definidas para este grupo todavía';

  @override
  String get needAlreadyExists => 'Ya existe una necesidad con este nombre';

  @override
  String deleteNeedConfirmation(String name) {
    return '¿Estás seguro de que quieres eliminar la necesidad \"$name\"?';
  }

  @override
  String needUsedByThings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Esta necesidad es usada por $count Cosas',
      one: 'Esta necesidad es usada por 1 Cosa',
    );
    return '$_temp0';
  }

  @override
  String thingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Cosas', one: '1 Cosa');
    return '$_temp0';
  }

  @override
  String metNeeds(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Necesidades cubiertas', one: 'Necesidad cubierta');
    return '$_temp0';
  }

  @override
  String get verificationEmailSent => 'Correo de verificación enviado';

  @override
  String get sendVerificationEmail => 'Enviar correo de verificación';

  @override
  String get verifyEmailToAddMembers =>
      'Verifica tu correo para ver las personas que te permiten añadirlas. Abre el enlace del correo y vuelve aquí.';

  @override
  String get nobodyAllowsYouYet =>
      'Nadie te ha permitido añadirle todavía. Pide a la persona que añada tu correo en sus ajustes, en \"Personas que pueden añadirme a grupos\".';

  @override
  String get allowListDescription =>
      'Añade el correo de cada persona que puede añadirte a sus grupos. Solo estas personas pueden encontrarte cuando añaden miembros.';

  @override
  String get allowListTitle => 'Personas que pueden añadirme a grupos';

  @override
  String get invalidEmail => 'Escribe una dirección de correo completa, sin acentos ni espacios';

  @override
  String get email => 'Correo electrónico';

  @override
  String get couldNotSaveChange => 'No se pudo guardar el cambio. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get couldNotSendVerificationEmail => 'No se pudo enviar el correo de verificación. Inténtalo de nuevo en unos minutos.';

  @override
  String get couldNotLoadPeopleWhoAllowYou =>
      'No se pudieron cargar las personas que te permiten añadirlas. Revisa tu conexión e inténtalo más tarde.';

  @override
  String get verifyEmailToEditAllowList =>
      'Verifica tu correo para elegir quién puede añadirte a grupos. Las personas que permitas ven este correo, así que debe ser tuyo.';

  @override
  String get memberWithoutProfile => 'No ha abierto la app desde la última actualización';

  @override
  String tooManyMembersAddedAtOnce(int count) {
    return 'Puedes añadir como máximo $count personas a la vez. Guarda y luego añade a las demás.';
  }

  @override
  String get memberDidNotAllowYou =>
      'No se pudo añadir a una de estas personas: no te ha permitido añadirla a grupos. Pídele que añada tu correo en sus ajustes, en \"Personas que pueden añadirme a grupos\".';

  @override
  String get couldNotDeleteGroup => 'No se pudo eliminar todo el grupo. Sigue existiendo con las Cosas que quedan: elimínalo otra vez para terminar.';

  @override
  String deleteGroupWarning(String name, num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'sus $count Cosas', one: 'su Cosa', zero: 'sus 0 Cosas');
    return '¿Eliminar $name y $_temp0 para siempre? Eres su único miembro. Nadie podrá recuperarlas, y tus Cosas de otros grupos pierden sus dependencias de ellas.';
  }

  @override
  String groupHasOtherMembersNow(String name) {
    return '$name ahora tiene otros miembros, así que no puedes eliminarlo. Abandónalo en su lugar.';
  }

  @override
  String get couldNotLoadGroupFromServer => 'No se pudo cargar el grupo del servidor. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get noResultsFound => 'No se encontraron resultados';

  @override
  String get hasDependenciesThatAreRequiredToBeFullyFinishedButCannotBeFullyFinished =>
      'Se han creado dependencias para esta Cosa que requieren que la otra Cosa esté completamente terminada, pero esas Cosas no se pueden completar. Ajusta estas dependencias para que solo requieran que la otra Cosa esté temporalmente terminada, o modifica la otra Cosa para que no sea infinitamente recurrente.';

  @override
  String get hasDependantsBlockedBecauseRequireThisThingToBeFullyFinished =>
      'Hay dependientes de esta Cosa que requieren que esta Cosa esté completamente terminada. Por favor, cambia los dependientes para que solo requieran que esta Cosa esté temporalmente terminada, o ajusta esta Cosa para que no sea infinitamente recurrente.';

  @override
  String finishedStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'fullyFinished': 'Completamente terminado',
      'temporallyFinished': 'Temporalmente terminado',
      'other': 'Estado desconocido',
    });
    return '$_temp0';
  }

  @override
  String get completionCriteria => 'Criterio de finalización';

  @override
  String get nameOrDescriptionRequired => 'El nombre o la descripción deben estar rellenados';

  @override
  String get circularDependenciesError => 'Esta Cosa tiene dependencias circulares';

  @override
  String get incompatibleDependenciesError =>
      'Las dependencias requieren que una Cosa esté completamente terminada, pero esa Cosa nunca podrá estarlo';

  @override
  String get nameRequired => 'El nombre es obligatorio';

  @override
  String get nothingToSave => 'No hay ada que guardar';

  @override
  String get allChangesSavedAutomatically => 'Los cambios en las Cosas requeridas se guardan automáticamente';

  @override
  String get readiness => 'Disponibilidad';

  @override
  String get completion => 'Finalización';

  @override
  String get archive => 'Archivo';

  @override
  String get timeRequired => 'Tiempo Requerido';

  @override
  String get filters => 'Filtros';

  @override
  String get filterByGroup => 'Filtrar por grupo';

  @override
  String get sortBy => 'Ordenar por';

  @override
  String get sortByUpdateDate => 'Recientes';

  @override
  String get sortByPrioritization => 'Priorización';

  @override
  String get system => 'Sistema';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Oscuro';

  @override
  String get userInformation => 'Información del usuario';

  @override
  String get userId => 'ID de usuario';

  @override
  String get noSessionOngoing => 'No hay ninguna sesión en curso';

  @override
  String get whichGroupsToWorkOn => '¿En qué grupos quieres trabajar?';

  @override
  String get selectGroupsForSession => 'Selecciona los grupos que quieres incluir en esta sesión';

  @override
  String get continueText => 'Continuar';

  @override
  String removeSomething(Object name) {
    return 'Quitar $name';
  }

  @override
  String get whichNeedsAreCovered => '¿Qué necesidades están cubiertas?';

  @override
  String get selectCoveredNeedsForSession => 'Selecciona las necesidades que actualmente están cubiertas';

  @override
  String get groupsAvoidanceType => 'Cómo tratar los grupos no seleccionados';

  @override
  String get deprioritize => 'Despriorizar';

  @override
  String get deprioritizeGroupsTooltip => 'Los grupos no seleccionados tendrán prioridad reducida pero pueden aparecer';

  @override
  String get avoid => 'Evitar';

  @override
  String get avoidGroupsTooltip => 'Los grupos no seleccionados solo aparecerán cuando no haya otras Cosas disponibles';

  @override
  String get highlyAvoid => 'Evitar bastante';

  @override
  String get highlyAvoidGroupsTooltip => 'Los grupos no seleccionados solo aparecerán cuando no haya otras Cosas disponibles';

  @override
  String get completelyAvoid => 'Evitar completamente';

  @override
  String get completelyAvoidGroupsTooltip => 'Los grupos no seleccionados nunca aparecerán';

  @override
  String get couldNotFinish => 'No he podido terminar';

  @override
  String get updateRemainingTime => 'Ajustar  el tiempo restante';

  @override
  String get thingDurationWillBeAdjustedForAllIterations => 'La duración de esta Cosa se ajustará para todas las iteraciones';

  @override
  String get dontChange => 'No cambiar';

  @override
  String get minimumImportanceRequired => 'Importancia mínima requerida';

  @override
  String get minimumImportanceRequiredDescription => 'Solo se recomendarán Cosas con al menos este nivel de importancia';

  @override
  String get selectMinimumImportance => '¿Cuál es el nivel mínimo de importancia para esta sesión?';

  @override
  String get anyImportance => 'Cualquier importancia';

  @override
  String get endSession => 'Terminar sesión';

  @override
  String get areYouSureEndSession => '¿Estás seguro de que quieres terminar la sesión?';

  @override
  String removeActiveThingOnEndSessionQuestion(Object thingName) {
    return '¿Quieres quitar también \"$thingName\" como tu Cosa activa?';
  }

  @override
  String get startSessionWithShortTask => 'Comenzar sesión con tarea corta';

  @override
  String get startSessionWithShortTaskDescription => 'Iniciar cada sesión con una tarea rápida para ganar impulso';

  @override
  String get motivationalMessageKeepGoing => '¡Sigamos adelante!';

  @override
  String get motivationalMessageStart => '¡Es hora de empezar!';

  @override
  String get sessionPlan => 'Plan de sesión';

  @override
  String get sessionPlanDescription => 'Aquí está la planificación de tu sesión actual basada en tus preferencias.';

  @override
  String get instanceNotConfiguredTitle => 'Esta instancia no está configurada';

  @override
  String get instanceNotConfiguredMissingProjectId =>
      'La compilación no indica qué proyecto de Firebase espera. Pasa FIREBASE_PROJECT_ID con --dart-define (o --dart-define-from-file), con el id de tu propio proyecto de Firebase. Consulta \"Instance values\" en things/README.md.';

  @override
  String instanceNotConfiguredProjectMismatch(String expected, String actual) {
    return 'La compilación espera el proyecto de Firebase \"$expected\", pero firebase_options.dart apunta a \"$actual\". Ejecuta \"flutterfire configure --project=$expected\" en la carpeta things, o corrige FIREBASE_PROJECT_ID. Consulta \"Instance values\" en things/README.md.';
  }
}
