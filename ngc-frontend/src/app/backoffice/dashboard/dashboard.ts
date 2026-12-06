import { ChangeDetectorRef, Component, OnInit } from '@angular/core';
import * as L from 'leaflet';
<<<<<<< HEAD
import { messageAlert } from '../../constants';
=======
import { COLLECTIONS, messageAlert } from '../../constants';
import { firstValueFrom } from 'rxjs';
import { Supabase } from '../../services/supabase';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import moment from 'moment';

>>>>>>> e9fd19a5b19e36d79b1aa2f29477380bac67fdd9

@Component({
  selector: 'app-dashboard',
  imports: [
    CommonModule,
    FormsModule
  ],
  templateUrl: './dashboard.html',
  styleUrl: './dashboard.css',
})
export class Dashboard implements OnInit {

  constructor(
<<<<<<< HEAD
    private ChangeDetector: ChangeDetectorRef
  ){}

  ngOnInit(): void {
    this.initMap();
  }

  map: any;
  currentCoords:[number, number] = [0,0];
  map_zoom: number = 14;
  user_marker: L.Marker<any> | undefined;
=======
    private ChangeDetector: ChangeDetectorRef,
    private Supabase: Supabase
  ) {}
  
  map: any;
  currentCoords:[number, number] = [0,0];
  user_marker: L.Marker<any> | undefined;
  map_zoom: number = 14;
>>>>>>> e9fd19a5b19e36d79b1aa2f29477380bac67fdd9

  route_icon = L.icon({
    iconUrl: 'images/pin.png',
    iconSize: [35,35]
  });

  user_icon = L.icon({
    iconUrl: 'images/user_pin.png',
    iconSize: [35,41]
  });
<<<<<<< HEAD
=======
  click_markers: L.Marker<any>[] = [];
  markers_info: any[] = [];
  current_movements: any[] = [];
  routes: any[] = [];
  users: any[] = [];
  totals: any = {};
  current_date: any;
  current_incidents: any[] = [];
  ngOnInit(): void {
    this.current_date = moment().format('YYYY-MM-DD');
    this.getUsers();
  }
  

  async getUsers() {
    let result_users: any = await firstValueFrom(this.Supabase.select(COLLECTIONS.USERS));
    if (!result_users.success) {
      messageAlert("Error", "Error al obtener los usuarios", "error");
      return;
    }
    this.users = result_users.data;
    this.totals.total_users = this.users.filter((u: any) => u.is_active).length;
    this.getRoutes();
  }
  
  async getRoutes() {
    let result_routes: any = await firstValueFrom(this.Supabase.select(COLLECTIONS.ROUTES));
    if (!result_routes.success) {
      messageAlert("Error", "Error al obtener las rutas de los movimientos", "error");
      return;
    }
    this.routes = result_routes.data;
    this.totals.total_routes = this.routes.length;
    this.getCurrentIncidents();
  }
  
  async getCurrentIncidents() {
    let result_current_incidents: any = await firstValueFrom(this.Supabase.select(COLLECTIONS.INCIDENTS, {filters: {created_at: this.current_date}}));
    if (!result_current_incidents.success) {
      messageAlert("Error", "Error al obtener los incidentes del dia", "error");
      return;
    }
    this.current_incidents = result_current_incidents.data;
    this.totals.total_incidents = this.current_incidents.length;
    this.totals.total_incidents_solveds = this.current_incidents.filter((i: any) => i.is_resolved).length;
    this.getCurrentMovements();
  }
  
  async getCurrentMovements() {
    let result_current_movements: any = await firstValueFrom(this.Supabase.select(COLLECTIONS.MOVEMENT_HISTORY, {filters: {is_moving: true}}));
    if (!result_current_movements.success) {
      messageAlert("Error", "Error al obtener los movimientos actuales", "error");
      return;
    }
    this.current_movements = result_current_movements.data;
    this.totals.total_movements = this.current_movements.length;
    if (this.current_movements.length) {
      
      this.current_movements.map((m: any) => {
        m.route = this.routes.find((r: any) => r.id === m.route_id);
        m.user = this.users.find((u: any) => u.id === m.user_id);
      });
      this.initMap();
    } else {
      this.initMap();
    }
  }
>>>>>>> e9fd19a5b19e36d79b1aa2f29477380bac67fdd9

  initMap() {
    if (this.map) {
      console.log("El mapa ya está inicializado. Evitando doble creación.");
      return; // Evita crear el mapa si ya existe
    }
    
    this.map = L.map('map').setView(this.currentCoords, this.map_zoom);
    L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png').addTo(this.map);
    this.getLocation();
  }

  getLocation() {
<<<<<<< HEAD
      if (navigator.geolocation) {
        navigator.geolocation.getCurrentPosition((position) => {
          let coords: [number, number] = [position.coords.latitude, position.coords.longitude];
          this.currentCoords = coords;
          if (this.user_marker) {
            this.user_marker.setLatLng(coords); 
          } else {
            this.user_marker = L.marker(coords, {
              icon: this.user_icon,
              draggable: true
            }).addTo(this.map).bindPopup("Estas aqui").openPopup();
          }
  
          this.user_marker.on("dragend", (event) => {
            let marker = event.target;
            let position = marker.getLatLng();
            marker.setLatLng(position).openPopup();
            this.map.setView(position, this.map_zoom);
            console.log(`Marker movido: posicion: ${position.lat} ${position.lng}`)
            this.ChangeDetector.detectChanges();  
          });
  
          this.map.setView(coords, this.map_zoom);
          this.ChangeDetector.detectChanges();
        }, () => {
          messageAlert("Aviso", "No se pudo obtener la Geolocalización", "warning");  
        })
      } else {
        messageAlert("Aviso", "Geolocalización no soportada para este navegador", "warning");
      }
    }
=======
    if (navigator.geolocation) {
      navigator.geolocation.getCurrentPosition((position) => {
        let coords: [number, number] = [position.coords.latitude, position.coords.longitude];
        this.currentCoords = coords;
        if (this.user_marker) {
          this.user_marker.setLatLng(coords); 
        } else {
          this.user_marker = L.marker(coords, {
            icon: this.user_icon,
            draggable: true
          }).addTo(this.map).bindPopup("Estas aqui").openPopup();
        }

        this.current_movements.map((c: any) => {
          let newMarker = L.marker([c.latitude, c.longitude], {
            icon: this.route_icon,
            draggable: true
          }).addTo(this.map).bindPopup(`${c.user.full_name.toUpperCase()} - ${c.route.origin_name.toUpperCase()}`).openPopup();
        });

        this.user_marker.on("dragend", (event) => {
          let marker = event.target;
          let position = marker.getLatLng();
          marker.setLatLng(position).openPopup();
          this.map.setView(position, this.map_zoom);
          console.log(`Marker movido: posicion: ${position.lat} ${position.lng}`)
          this.ChangeDetector.detectChanges();  
        });

        this.map.setView(coords, this.map_zoom);
        this.ChangeDetector.detectChanges();
      }, () => {
        messageAlert("Aviso", "No se pudo obtener la Geolocalización", "warning");  
      })
    } else {
      messageAlert("Aviso", "Geolocalización no soportada para este navegador", "warning");
    }
  }


>>>>>>> e9fd19a5b19e36d79b1aa2f29477380bac67fdd9

}
