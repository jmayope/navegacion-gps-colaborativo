import { ChangeDetectorRef, Component, OnInit } from '@angular/core';
import { Subject } from 'rxjs';
import { Main } from '../../services/main';
import { REPORT_COLUMNS } from '../../constants';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { BsModalRef } from 'ngx-bootstrap/modal';

@Component({
  selector: 'app-report-view',
  imports: [
    CommonModule,
    FormsModule
  ],
  templateUrl: './report-view.html',
  styleUrl: './report-view.css',
})
export class ReportView implements OnInit {

  constructor(
    private Main: Main,
    private ChangeDetector: ChangeDetectorRef,
    public modalRef: BsModalRef,
  ) {

  }

  results!: any;
  filters!: any;
  title!: any;
  public onClose: Subject<any> = new Subject<any>();
  user_loged: any;
  today = new Date();
  ngOnInit(): void {
    this.user_loged = this.Main.getSession();
    console.log(this.results);
    if (this.results) {
      this.filters.editing = true;
    } else {
      this.results = [];
    }
    this.loadReport();
    console.log(this.filters);
  }

  columns: any[] = [];

  data: any[] = [];

  reportTitle = '';

  loadReport(): void {

    this.columns = REPORT_COLUMNS[this.filters.function];

    this.data = this.results;

    this.reportTitle = this.title;
    this.ChangeDetector.detectChanges();
  }

  printReport() {
    window.print();
  }


}
