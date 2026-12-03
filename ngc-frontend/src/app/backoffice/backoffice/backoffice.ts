import { CommonModule } from '@angular/common';
import { ChangeDetectorRef, Component, HostListener, OnInit } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Router, RouterOutlet } from '@angular/router';
import { Main } from '../../services/main';
import { APP_NAME, COLLECTIONS, messageAlert } from '../../constants';
import { firstValueFrom } from 'rxjs';
import { Supabase } from '../../services/supabase';

@Component({
  selector: 'app-backoffice',
  imports: [
    CommonModule,
    FormsModule,
    RouterOutlet
  ],
  templateUrl: './backoffice.html',
  styleUrl: './backoffice.css',
})
export class Backoffice implements OnInit {

  constructor(
    private Main: Main,
    private Router: Router,
    private ChangeDetector: ChangeDetectorRef,
    private Supabase: Supabase
  ) {}

  app_name: string = APP_NAME;
  incidents: any[] = [];
  companions: any[] = [];
  ngOnInit(): void {
    this.user_loged = this.Main.getSession();
    let parts = this.user_loged.full_name.split(" ");
    this.user_loged.short_name = `${parts[2]} ${parts[0]}`;
    this.activeModule = sessionStorage.getItem('menuSelected') || 'Inicio';
    this.getBadgeData();
  }
  
  async getBadgeData() {
    let result_current_incidents: any = await firstValueFrom(this.Supabase.select(COLLECTIONS.INCIDENTS, {filters: {is_resolved: false}}));
    if (!result_current_incidents.success) {
      messageAlert("Error", "Error al obtener los incidentes", "error");
      return;
    }
    this.incidents = result_current_incidents.data;
    if (this.incidents.length) {
      let incident_module: any = this.modules.find((m: any) => m.id === 4);
      if (incident_module) {
        incident_module.badge = this.incidents.length;
      }
    }

    let result_companions: any = await firstValueFrom(this.Supabase.select(COLLECTIONS.MOVEMENT_HISTORY, {filters: {is_companion: true}}));
    if (!result_companions.success) {
      messageAlert("Error", "Error al obtener los acompañantes", "error");
      return;
    }
    this.companions = result_companions.data;
    if (this.companions.length) {
      let companion_module: any = this.modules.find((m: any) => m.id === 5);
      if (companion_module) {
        companion_module.badge = this.companions.length;
      }
    }
    this.ChangeDetector.detectChanges();
  }

  user_loged: any;
  // =========================================================
  // SIDEBAR
  // =========================================================

  sidebarCollapsed = false;
  mobileSidebarOpen = false;


  // =========================================================
  // MENÚ DE USUARIO
  // =========================================================

  userDropdownOpen = false;


  // =========================================================
  // MÓDULO ACTIVO
  // =========================================================

  activeModule = 'Inicio';

  modules: any[] = [
    { id: 1, code: 'Inicio', name: 'Inicio', icon: 'fa-solid fa-house', route: 'backoffice/tablero' },
    { id: 2, code: 'Usuarios', name: 'Usuarios', icon: 'fa-solid fa-users', route: 'backoffice/administracion-de-personas' },
    { id: 3, code: 'Rutas', name: 'Rutas', icon: 'fa-solid fa-route', route: 'backoffice/administracion-de-rutas' },
    { id: 4, code: 'Incidencias', name: 'Incidencias', icon: 'fa-solid fa-triangle-exclamation', route: 'backoffice/administracion-de-incidentes' },  
    { id: 5, code: 'Acompañamiento', name: 'Acompañamiento', icon: 'fa-solid fa-user-shield', route: 'backoffice/acompaniamiento' },
    { id: 6, code: 'Movimientos', name: 'Historial de Movimientos', icon: 'fa-solid fa-clock-rotate-left', route: 'backoffice/historial-de-movimientos' },
    { id: 7, code: 'Chat', name: 'Chats y Comparticiones', icon: 'fa-solid fa-comment-dots', route: 'backoffice/chat-y-comparticiones' },
    { id: 8, code: 'Reportes', name: 'Reportes', icon: 'fa-solid fa-file-lines', route: 'backoffice/reporteria' },
    { id: 7, code: 'Configuración', name: 'Configuración', icon: 'fa-solid fa-gear', route: 'backoffice/configuracion' },
  ];


  // =========================================================
  // RESPONSIVE
  // =========================================================

  isMobile(): boolean {
    return window.innerWidth < 992;
  }


  // =========================================================
  // SIDEBAR
  // =========================================================

  toggleSidebar(): void {

    if (this.isMobile()) {

      this.closeMobileSidebar();

    } else {

      this.sidebarCollapsed = !this.sidebarCollapsed;

    }

  }


  openMobileSidebar(): void {

    if (this.isMobile()) {

      this.mobileSidebarOpen = true;

    }

  }


  closeMobileSidebar(): void {

    this.mobileSidebarOpen = false;

  }


  // =========================================================
  // MENÚ DE USUARIO
  // =========================================================

  toggleUserMenu(event?: Event): void {

    event?.stopPropagation();

    this.userDropdownOpen =
      !this.userDropdownOpen;

  }


  closeUserMenu(): void {

    this.userDropdownOpen = false;

  }


  // =========================================================
  // NAVEGACIÓN
  // =========================================================

  selectModule(module: string): void {

    this.activeModule = module;
    sessionStorage.setItem('menuSelected', module);
    if (this.isMobile()) {
      this.closeMobileSidebar();
    }
    console.log(module);
    let moduleSelected: any = this.modules.find((m: any) => m.code === module);
    if (moduleSelected) {
      this.Router.navigate([moduleSelected.route]);
    }
  }


  // =========================================================
  // RESIZE
  // =========================================================

  @HostListener('window:resize')
  onResize(): void {

    if (!this.isMobile()) {

      this.mobileSidebarOpen = false;

    }

  }


  // =========================================================
  // CLICK FUERA DEL MENÚ
  // =========================================================

  @HostListener('document:click')
  onDocumentClick(): void {

    this.userDropdownOpen = false;

  }

  logout() {
    this.Main.destroySession();
    this.Router.navigate(["autenticacion/iniciar-sesion"]);
  }

  goToProfile() {
    this.activeModule = 'Inicio';    
    sessionStorage.setItem("menuSelected", this.activeModule);
    this.Router.navigate(["backoffice/perfil"]);
  }

  goToSetting() {
    this.activeModule = 'Inicio';    
    sessionStorage.setItem("menuSelected", this.activeModule);
    this.Router.navigate(["backoffice/configuracion"]);
  }

}
