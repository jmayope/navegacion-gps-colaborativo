import Swal from "sweetalert2";

export const API_URI = "http://localhost:8080/api";
export const TOKEN_NAME = 'NGS-TOKEN';
export const APP_NAME = 'Ruta Segura';

export const SUPABASE_URL = "https://vkandgvzpxpyvijwwaaj.supabase.co/rest/v1/";
export const SUPABASE_API_KEY = "sb_publishable_657f3Z1zxNcI_hAOr64mcA_LCaeCrWl";



export const COLLECTIONS = {
  USERS: 'users',
  USER_SESSIONS: 'user_sessions',
  CHATS: 'chats',
  ROUTES: 'routes',
  INCIDENTS: 'incidents',
  SEGMENTS: 'segments',
  SEGMENT_DETAILS: 'segment_details',
  ROUTE_QUERIES: 'route_queries',
  MOOD_STATES: 'mood_states',
  MOVEMENT_HISTORY: 'movement_history',
  COMPANION_REQUESTS: 'companion_requests',
  REPORTS: 'reports'
};

export const REPORT_TYPES = [
  {name: 'Usuarios', function: 'get_users'},
  {name: 'Rutas', function: 'get_routes'},
  {name: 'Incidentes', function: 'get_incidents'},
  {name: 'Acompañantes', function: 'get_companion_requests'},
];

export const STATUS_COMPLETED = 'completed';
export const STATUS_IN_PROGRESS = 'in_progress';
export const STATUS_PLANNING = 'planning';

export function getStatusInfo(status: string) {
  switch (status) {
    case STATUS_COMPLETED:
      return {name: 'Completado', color: 'success'};
    case STATUS_IN_PROGRESS:
      return {name: 'En progreso', color: 'warning'};
    case STATUS_PLANNING:
      return {name: 'Planificado', color: 'primary'};
    default:
      return {name: 'Sin estado', color: 'dark'};
  }
}

export const NUM_ROWS = [5,10,20,50,100];

export function buildPagination(total: number, rows: number) {
    let pages = [];
    for (let p = 1; p <= Math.ceil(total / rows); p++) {
      pages.push(p);
    }
    return pages;
}

export function generateRandomString(length: number) {
  const characters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#$%^&*()';
  let result = '';
  for (let i = 0; i < length; i++) {
    result += characters.charAt(Math.floor(Math.random() * characters.length));
  }
  return result;
}

export const DOCUMENT_TYPES = [
  {id: 'DNI', name: "DNI"},
  {id: 'CE', name: "Carnet de Extranjeria"},
  {id: 'PAS', name: "Pasaporte"},
];

export const ROUTE_STATUS = [
  { id: 'planning', name: 'Planificación', }, 
  { id: 'in_progress', name: 'En progreso', }, 
  { id: 'completed', name: 'Completado', }, 
  { id: 'cancelled', name: 'Cancelado', }
];

export const STATUS_RECORDS = [
  {id: true, name: "Activo" },
  {id: false, name: "Inactivo" },
];

export const VERIFIEDS_RECORDS = [
  {id: true, name: "Verificado" },
  {id: false, name: "No Verificado" },
];

export function loadingAlert(message: string, timerInSeconds?: number) {
  if (timerInSeconds) {
    Swal.fire({
      html: `
        <div class="spinner-grow text-primary" role="status">
          <span class="visually-hidden">Loading...</span>
        </div>
        <div class="spinner-grow text-secondary" role="status">
          <span class="visually-hidden">Loading...</span>
        </div>
        <div class="spinner-grow text-success" role="status">
          <span class="visually-hidden">Loading...</span>
        </div><br>${message}
      `,
      timer: timerInSeconds * 1000,
      allowEscapeKey: false,
      allowOutsideClick: false,
      showConfirmButton: false,
      showCancelButton: false
    });
  } else {
    Swal.fire({
      html: `
        <div class="spinner-grow text-primary" role="status">
          <span class="visually-hidden">Loading...</span>
        </div>
        <div class="spinner-grow text-secondary" role="status">
          <span class="visually-hidden">Loading...</span>
        </div>
        <div class="spinner-grow text-success" role="status">
          <span class="visually-hidden">Loading...</span>
        </div><br>${message}
      `,
      allowEscapeKey: false,
      allowOutsideClick: false,
      showConfirmButton: false,
      showCancelButton: false
    });
  }
}

export function messageAlert(title: any, message: string, icon: string) {
  let icons: any = {
    'success': 'success',
    'error': 'error',
    'warning': 'warning',
    'info': 'info',
  }
  Swal.fire({
    text: message,
    icon: icons[icon]
  });
}

export const REPORT_COLUMNS: any = {

  // =====================================================
  // 1. REPORTE DE RUTAS
  // =====================================================
  get_routes: [
    { field: 'id', label: 'Código' },
    { field: 'user_name', label: 'Usuario' },
    { field: 'user_email', label: 'Correo electrónico' },
    { field: 'origin_name', label: 'Origen' },
    { field: 'origin_address', label: 'Dirección de origen' },
    { field: 'destination_name', label: 'Destino' },
    { field: 'destination_address', label: 'Dirección de destino' },
    { field: 'estimated_distance', label: 'Distancia (km)' },
    { field: 'estimated_duration', label: 'Duración (min)' },
    { field: 'is_favorite', label: 'Favorita' },
    { field: 'status', label: 'Estado' },
    { field: 'segment_count', label: 'Segmentos' },
    { field: 'incident_count', label: 'Incidencias' },
    { field: 'started_at', label: 'Fecha de inicio' },
    { field: 'completed_at', label: 'Fecha de finalización' },
    { field: 'created_at', label: 'Fecha de creación' },
    { field: 'updated_at', label: 'Última actualización' }
  ],

  // =====================================================
  // 2. REPORTE DE INCIDENCIAS
  // =====================================================
  get_incidents: [
    { field: 'id', label: 'Código' },
    { field: 'user_name', label: 'Usuario reportante' },
    { field: 'user_email', label: 'Correo electrónico' },
    { field: 'route_id', label: 'Código de ruta' },
    { field: 'segment_id', label: 'Código de segmento' },
    { field: 'incident_type', label: 'Tipo de incidencia' },
    { field: 'severity', label: 'Nivel de gravedad' },
    { field: 'description', label: 'Descripción' },
    { field: 'location_address', label: 'Dirección' },
    { field: 'location_lat', label: 'Latitud' },
    { field: 'location_lng', label: 'Longitud' },
    { field: 'is_panic', label: 'Alerta SOS' },
    { field: 'is_resolved', label: 'Resuelta' },
    { field: 'resolved_at', label: 'Fecha de resolución' },
    { field: 'report_photo_url', label: 'Fotografía' },
    { field: 'created_at', label: 'Fecha de reporte' }
  ],

  // =====================================================
  // 3. REPORTE DE USUARIOS
  // =====================================================
  get_users: [
    { field: 'id', label: 'Código' },
    { field: 'full_name', label: 'Nombre completo' },
    { field: 'email', label: 'Correo electrónico' },
    { field: 'phone', label: 'Teléfono' },
    { field: 'document_type', label: 'Tipo de documento' },
    { field: 'document_number', label: 'Número de documento' },
    { field: 'is_active', label: 'Activo' },
    { field: 'is_verified', label: 'Verificado' },
    { field: 'is_admin', label: 'Administrador' },
    { field: 'last_activity_at', label: 'Última actividad' },
    { field: 'created_at', label: 'Fecha de registro' }
  ],

  // =====================================================
  // 4. REPORTE DE ACOMPAÑAMIENTOS
  // =====================================================
  get_companion_requests: [
    { field: 'id', label: 'Código' },
    { field: 'user_id', label: 'Código del usuario' },
    { field: 'user_name', label: 'Usuario acompañado' },
    { field: 'applicant_id', label: 'Código del solicitante' },
    { field: 'applicant_name', label: 'Solicitante' },
    { field: 'route_id', label: 'Código de ruta' },
    { field: 'origin_name', label: 'Origen' },
    { field: 'destination_name', label: 'Destino' },
    { field: 'status', label: 'Aceptado' },
    { field: 'notes', label: 'Observaciones' },
    { field: 'created_at', label: 'Fecha de solicitud' }
  ],
}