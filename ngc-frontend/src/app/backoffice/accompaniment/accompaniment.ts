import { ChangeDetectorRef, Component, OnInit } from '@angular/core';
import { Main } from '../../services/main';
import { Supabase } from '../../services/supabase';
import { firstValueFrom } from 'rxjs';
import { COLLECTIONS, messageAlert } from '../../constants';
import * as L from 'leaflet';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';

@Component({
  selector: 'app-accompaniment',
  imports: [
    CommonModule,
    FormsModule
  ],
  templateUrl: './accompaniment.html',
  styleUrl: './accompaniment.css',
})
export class Accompaniment implements OnInit {

  constructor(
    private Main: Main,
    private Supabase: Supabase,
    private ChangeDetector: ChangeDetectorRef
  ) {}

  ngOnInit() {
    this.getCompanionRequests();
  }

  companion_requests: any[] = [];
  movement_histories: any[] = [];
  users: any[] = [];

  map: any;
  currentCoords:[number, number] = [0,0];
  user_marker: L.Marker<any> | undefined;
  map_zoom: number = 14;

  route_icon = L.icon({
    iconUrl: 'images/pin.png',
    iconSize: [35,35]
  });

  user_icon = L.icon({
    iconUrl: 'images/user_pin.png',
    iconSize: [35,41]
  });
  click_markers: L.Marker<any>[] = [];
  markers_info: any[] = [];
  session_selected: any;


  async getCompanionRequests() {
    let result_companion_requests: any = await firstValueFrom(this.Supabase.select(COLLECTIONS.COMPANION_REQUESTS));
    if (!result_companion_requests.success) {
      messageAlert("Error", "Error al obtener las solicitudes de acompañamiento", "error");
      return;
    }
    this.companion_requests = result_companion_requests.data;
    
    let result_companions: any = await firstValueFrom(this.Supabase.select(COLLECTIONS.USERS, {filters: {id: [...new Set(this.companion_requests.map((cm: any) => cm.user_id))]}}));
    if (!result_companions.success) {
      messageAlert("Error", "Error al obtener los acompañamiento", "error");
      return;
    }

    let result_movement_histories: any = await firstValueFrom(this.Supabase.select(COLLECTIONS.MOVEMENT_HISTORY, {filters: {route_id: [...new Set(this.companion_requests.map((cm: any) => cm.route_id))]}}));
    if (!result_movement_histories.success) {
      messageAlert("Error", "Error al obtener los movimientos con acompañantes", "error");
      return;
    }

    this.movement_histories = result_movement_histories.data;

    let result_users: any = await firstValueFrom(this.Supabase.select(COLLECTIONS.USERS, {filters: {id: [...new Set(this.movement_histories.map((m: any) => m.user_id))]}}));
    if (!result_users.success) {
      messageAlert("Error", "Error al obtener los usuarios", "error");
      return;
    }

    this.users = result_users.data;

    this.initMap();
  }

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

  toggleSession(companion_request: any) {
    this.session_selected = structuredClone(companion_request);
  }

}
