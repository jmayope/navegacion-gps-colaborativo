import { CommonModule } from '@angular/common';
import { Component, OnInit } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { firstValueFrom } from 'rxjs';
import { Main } from '../../services/main';
import { Supabase } from '../../services/supabase';
import moment from 'moment';
import { COLLECTIONS, loadingAlert, messageAlert, REPORT_TYPES } from '../../constants';
import Swal from 'sweetalert2';
import { BsModalRef, BsModalService } from 'ngx-bootstrap/modal';
import { ReportView } from '../../modals/report-view/report-view';

@Component({
  selector: 'app-reports',
  imports: [
    CommonModule,
    FormsModule
  ],
  templateUrl: './reports.html',
  styleUrl: './reports.css',
})
export class Reports implements OnInit {

  constructor(
    private Main: Main,
    private Supabase: Supabase,
    private ModalService: BsModalService,
  ) {

  }

  modalRef?: BsModalRef;

  filters: any = {};
  results: any[] = [];
  reports: any[] = [];
  report_types: any[] = REPORT_TYPES;


  ngOnInit(): void {
    loadingAlert("Cargando información de reportes");
    this.getReports();  
  }

  async getReports() {
    let result: any = await firstValueFrom(this.Supabase.select(COLLECTIONS.REPORTS));
    if (!result.success) {
      messageAlert("Error", "Error al listar los reportes", "error");
      return;
    }
    this.reports = result.data;
    this.reports.map((r: any) => {
      r.params = JSON.parse(r.parameters);
    });
    Swal.close();
  }

  getReportTypeName(funct: string) {
    return (REPORT_TYPES.find((r: any) => r.function === funct) || {name: 'Ninguna'}).name;
  }

  async getFunction(is_view: boolean = false) {
    if (this.filters.function) {

      let params: any = {};
      switch (this.filters.function) {
        case 'get_routes':
          params = {
            'p_start_date': this.filters.start_date,
            'p_end_date': this.filters.end_date,
            'p_search': null,
            'p_status': null,
            'p_is_favorite': null,
            'p_user_id': null,
            'p_limit': 20,
            'p_offset': 0,
          };
          break;
        case 'get_incidents':
          params = {
            'p_start_date': this.filters.start_date,
            'p_end_date': this.filters.end_date,
            'p_search': null,
            'p_incident_type': null,
            'p_is_panic': true,
            'p_limit': 20,
            'p_offset': 0,
          };
          break;
        case 'get_companion_requests':
          params = {
            'p_start_date': this.filters.start_date,
            'p_end_date': this.filters.end_date,
            'p_search': null,
            'p_status': false,
            'p_limit': 20,
            'p_offset': 0,
          };
          break;
        case 'get_users':
          params = {
            'p_start_date': this.filters.start_date,
            'p_end_date': this.filters.end_date,
            'p_search': null,
            'p_is_active': true,
            'p_is_verified': null,
            'p_limit': 20,
            'p_offset': 0,
          }
          break;
        default:
          break;
      }
      let result: any = await firstValueFrom(this.Supabase.rpc(this.filters.function, params));
      console.log(result);
      if (!result.success) {
        messageAlert("Error", "Error al buscar datos del reporte", "error");
        return;
      }
      if (!result.data.length) {
        messageAlert("Aviso", "No se tiene registros que mostrar", "success");
        return;
      }
      this.results = result.data;
      if (!is_view) {
        let new_report: any = {
          function_name: this.filters.function,
          parameters: JSON.stringify(params)
        };
        let result_report: any = await firstValueFrom(this.Supabase.insert(COLLECTIONS.REPORTS, new_report));
        if (!result_report.success) {
          messageAlert("Error", "Error al guardar el reporte", "error");
          return;
        }
      }
      this.getReports();
      this.viewReportResult();
    } else {
      messageAlert("Validación", "Necesitas selección un tipo de reporte", "warning");
      return;
    }

  }

  viewReportResult() {
    const initialState = {
      title: `REPORTE DE ${this.getReportTypeName(this.filters.function)}`,
      filters: structuredClone(this.filters),
      results: structuredClone(this.results)
    };
    this.modalRef = this.ModalService.show(ReportView, {class: 'modal-lg', initialState});
  }

  toggleReport(report: any) {
    this.filters.function = report.function_name;
    this.filters.start_date = report.params.p_start_date;
    this.filters.end_date = report.params.p_end_date;
    this.getFunction(true);
  }

}
