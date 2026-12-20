# Entity Page Pattern & Form Handling Reference

Standard structure for entity pages following existing examples (`Currency`, `Unit`, `Language`).

## 1. List Page (`<entity>s.component`)

- Table with sorting, pagination, search/filter, and bulk delete.
- Links to detail pages using `.ref-badge`.

```typescript
@Component({
  selector: 'app-units',
  imports: [CommonModule, RouterModule, FormsModule, TranslocoModule],
  changeDetection: ChangeDetectionStrategy.OnPush
})
export class UnitsComponent implements OnInit {
  units = signal<Unit[]>([]);
  selectedUnits = signal<Set<string>>(new Set());

  permissionService = inject(PermissionService);
  sessionService = inject(SessionService);
  private unitsService = inject(UnitsService);
  private transloco = inject(TranslocoService);

  lang = computed(() => this.sessionService.language());

  ngOnInit(): void {
    this.loadUnits();
  }

  loadUnits(): void {
    this.unitsService.getUnits().subscribe(response => {
      this.units.set(response.items);
    });
  }

  deleteSelected(): void {
    if (!confirm(this.transloco.translate('common.messages.confirmDeleteMultiple', { count: this.selectedUnits().size }))) return;

    this.unitsService.bulkDelete(Array.from(this.selectedUnits())).subscribe(() => {
      this.loadUnits();
      this.selectedUnits.set(new Set());
    });
  }
}
```

## 2. Detail Page (`detail/<entity>-detail.component`)

- Card layout using `app-localized-stringfield-view` for localized fields.
- Permission-gated Edit and Delete buttons.

```html
<div class="card">
  <div class="card-header">
    <h2>{{ 'pages.units.details' | transloco }}</h2>
  </div>
  <div class="card-body">
    <div class="row mb-3">
      <label class="col-sm-3 col-form-label">{{ 'common.fields.symbol' | transloco }}:</label>
      <div class="col-sm-9">
        <span class="ref-badge">{{ unit().symbol }}</span>
      </div>
    </div>

    <app-localized-stringfield-view
      [values]="unit().name"
      [fieldLabel]="'Name'">
    </app-localized-stringfield-view>

    @if (permissionService.hasWritePermission('Unit')) {
      <button (click)="onEdit()" class="btn btn-primary">{{ 'common.actions.edit' | transloco }}</button>
    }
    @if (permissionService.hasDeletePermission('Unit')) {
      <button (click)="onDelete()" class="btn btn-danger">{{ 'common.actions.delete' | transloco }}</button>
    }
  </div>
</div>
```

## 3. Form Page (`form/<entity>-form.component`)

- Supports both add and edit modes with reactive forms, `LocalizedStringfieldEditComponent`, and `ReferenceEditComponent`.

```typescript
@Component({
  selector: 'app-unit-form',
  imports: [
    ReactiveFormsModule,
    LocalizedStringfieldEditComponent,
    ReferenceEditComponent
  ],
  changeDetection: ChangeDetectionStrategy.OnPush
})
export class UnitFormComponent implements OnInit {
  form!: FormGroup;
  isEditMode = signal(false);
  nameLanguages = signal<string[]>([]);
  originalData = signal<UnitRestEntity | null>(null);
  fieldErrors = signal<Map<string, string[]>>(new Map());

  private fb = inject(FormBuilder);
  private route = inject(ActivatedRoute);
  private router = inject(Router);
  private sessionService = inject(SessionService);
  private unitsService = inject(UnitsService);

  mandatoryLanguages = computed(() =>
    this.sessionService.availableLanguages().filter(l => l.mandatory).map(l => l.isoKey)
  );

  ngOnInit(): void {
    const symbol = this.route.snapshot.paramMap.get('symbol');
    this.isEditMode.set(!!symbol);
    this.initForm();

    if (!this.isEditMode()) {
      this.nameLanguages.set(this.sessionService.availableLanguages().map(l => l.isoKey));
    } else {
      this.loadUnit(symbol!);
    }
  }

  initForm(): void {
    const formConfig: Record<string, unknown> = {
      symbol: [{ value: '', disabled: this.isEditMode() }, Validators.required],
      measure: ['']
    };
    this.sessionService.availableLanguages().forEach(lang => {
      formConfig[`name_${lang.isoKey}`] = ['', lang.mandatory ? Validators.required : []];
    });
    this.form = this.fb.group(formConfig);
  }

  loadUnit(id: string): void {
    this.unitsService.getById(id).subscribe(unit => {
      this.originalData.set(unit);
      this.form.patchValue({ symbol: unit.symbol, measure: unit.measure });
      Object.entries(unit.name).forEach(([lang, value]) => {
        const controlName = `name_${lang}`;
        if (this.form.contains(controlName)) {
          this.form.get(controlName)?.setValue(value);
        } else {
          this.form.addControl(controlName, this.fb.control(value));
          this.nameLanguages.update(langs => [...langs, lang]);
        }
      });
    });
  }

  removeLanguage(lang: string): void {
    if (this.mandatoryLanguages().includes(lang)) return;
    this.nameLanguages.update(langs => langs.filter(l => l !== lang));
    this.form.get(`name_${lang}`)?.setValue('', { emitEvent: true });
  }

  addLanguage(lang: string): void {
    if (!this.nameLanguages().includes(lang)) {
      this.nameLanguages.update(langs => [...langs, lang]);
    }
  }

  onSave(): void {
    if (this.form.invalid) {
      this.form.markAllAsTouched();
      return;
    }

    const data = this.buildRestEntity();
    const request$ = this.isEditMode()
      ? this.unitsService.update(data.symbol, data)
      : this.unitsService.create(data);

    request$.subscribe({
      next: () => {
        const target = this.isEditMode()
          ? ['/' + this.sessionService.language(), 'units', data.symbol]
          : ['/' + this.sessionService.language(), 'units'];
        this.router.navigate(target);
      },
      error: (error) => {
        if (error.status === 400 && error.error?.$messages) {
          this.handleValidationErrors(error.error.$messages);
        }
      }
    });
  }

  handleValidationErrors(messages: Message[]): void {
    const errorMap = new Map<string, string[]>();
    messages.forEach(msg => {
      msg.fields?.forEach(field => {
        const errors = errorMap.get(field) || [];
        errors.push(msg.message);
        errorMap.set(field, errors);
      });
    });
    this.fieldErrors.set(errorMap);
  }

  buildRestEntity(): UnitRestEntity {
    const formValue = this.form.getRawValue();
    const name: Record<string, string> = {};
    this.nameLanguages().forEach(lang => {
      const value = formValue[`name_${lang}`];
      if (value) name[lang] = value;
    });
    return { symbol: formValue.symbol, name, measure: formValue.measure };
  }
}
```

## 4. Routes (`app.routes.ts`)

Routes are nested under the `:lang` prefix:

```typescript
{
  path: ':lang',
  children: [
    { path: 'units', component: UnitsComponent },
    { path: 'units/add', component: UnitFormComponent },
    { path: 'units/:symbol', component: UnitDetailComponent },
    { path: 'units/:symbol/edit', component: UnitFormComponent }
  ]
}
```

## 5. Navigation Links

**`apps-libs/core/src/lib/components/sidebar/sidebar.component.html` (menu items are normally registered via `MenuRegistryLoader`):**

```html
@if (permissionService.hasReadPermission('Unit')) {
  <a [routerLink]="['/' + lang(), 'units']" class="list-group-item list-group-item-action py-2 ripple" routerLinkActive="active">
    <i class="bi bi-rulers me-3"></i><span>{{ 'components.sidebar.units' | transloco }}</span>
  </a>
}
```

**`apps/priceprovider/src/app/pages/home/home.html`:**

```html
@if (permissionService.hasReadPermission('Unit')) {
  <div class="col-md-4">
    <div class="card">
      <div class="card-body">
        <h5 class="card-title">{{ 'pages.units.title' | transloco }}</h5>
        <p class="card-text">{{ 'pages.units.description' | transloco }}</p>
        <a [routerLink]="['/' + lang(), 'units']" class="btn btn-primary">{{ 'pages.units.viewAll' | transloco }}</a>
      </div>
    </div>
  </div>
}
```
