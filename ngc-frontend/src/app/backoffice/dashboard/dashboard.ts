import { ChangeDetectorRef, Component, OnInit } from '@angular/core';
import * as L from 'leaflet';
import { messageAlert } from '../../constants';

@Component({
  selector: 'app-dashboard',
  imports: [],
  templateUrl: './dashboard.html',
  styleUrl: './dashboard.css',
})
export class Dashboard implements OnInit {

  constructor(
    private ChangeDetector: ChangeDetectorRef
  ){}

  ngOnInit(): void {
    this.initMap();
  }

  map: any;
  currentCoords:[number, number] = [0,0];
  map_zoom: number = 14;
  user_marker: L.Marker<any> | undefined;

  route_icon = L.icon({
    iconUrl: 'images/pin.png',
    iconSize: [35,35]
  });

  user_icon = L.icon({
    iconUrl: 'images/user_pin.png',
    iconSize: [35,41]
  });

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

}
