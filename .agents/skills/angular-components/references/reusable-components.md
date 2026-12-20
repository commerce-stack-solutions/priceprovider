# Reusable UI Components Reference

Full usage examples for shared UI components in `apps/priceprovider/`.

## 1. Localized String Field Edit (`app-localized-stringfield-edit`)

For editing multi-language text fields (names, descriptions, etc.). Mandatory languages are loaded dynamically from the backend via `SessionService` (`/admin/api/languages?q=active:true`) rather than hardcoded.

```typescript
import { ChangeDetectionStrategy, Component, computed, inject, OnInit, signal } from '@angular/core';
import { FormBuilder, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { LocalizedStringfieldEditComponent } from './components/localized-stringfield-edit/localized-stringfield-edit.component';
import { SessionService } from '../service/session.service';

@Component({
  selector: 'app-product-form',
  imports: [LocalizedStringfieldEditComponent, ReactiveFormsModule],
  changeDetection: ChangeDetectionStrategy.OnPush
})
export class ProductFormComponent implements OnInit {
  private fb = inject(FormBuilder);
  private sessionService = inject(SessionService);

  form!: FormGroup;
  nameLanguages = signal<string[]>([]);
  fieldErrors = signal<Map<string, string[]>>(new Map());
  isEditMode = signal(false);

  mandatoryLanguages = computed(() =>
    this.sessionService.availableLanguages().filter(l => l.mandatory).map(l => l.isoKey)
  );

  ngOnInit(): void {
    this.initForm();
    this.nameLanguages.set(this.sessionService.availableLanguages().map(l => l.isoKey));
  }

  initForm(): void {
    const formConfig: Record<string, unknown> = {};
    this.sessionService.availableLanguages().forEach(lang => {
      formConfig[`name_${lang.isoKey}`] = ['', lang.mandatory ? Validators.required : []];
    });
    this.form = this.fb.group(formConfig);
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
}
```

```html
<form [formGroup]="form">
  <app-localized-stringfield-edit
    [form]="form"
    [fieldPrefix]="'name_'"
    [fieldLabel]="'Product Name'"
    [configuredLanguages]="nameLanguages"
    [fieldErrors]="fieldErrors"
    [isEditMode]="isEditMode()"
    (removeLanguageEvent)="removeLanguage($event)"
    (addLanguageEvent)="addLanguage($event)">
  </app-localized-stringfield-edit>
</form>
```

## 2. Reference Edit (`app-reference-edit`)

For editing single reference fields (foreign keys) with paginated backend autocomplete.

```typescript
import { ChangeDetectionStrategy, Component, computed, inject } from '@angular/core';
import { FormBuilder, FormGroup, ReactiveFormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { ReferenceEditComponent, ReferenceDataSourceResult } from './components/reference-edit/reference-edit.component';
import { SessionService } from '../service/session.service';

@Component({
  selector: 'app-price-form',
  imports: [ReferenceEditComponent, ReactiveFormsModule],
  changeDetection: ChangeDetectionStrategy.OnPush
})
export class PriceFormComponent {
  private fb = inject(FormBuilder);
  private unitsService = inject(UnitsService);
  private router = inject(Router);
  private sessionService = inject(SessionService);
  lang = computed(() => this.sessionService.language());

  form: FormGroup = this.fb.group({
    unitRef: ['']
  });

  unitsDataSource = (searchTerm: string, page: number): Observable<ReferenceDataSourceResult> => {
    return this.unitsService.getUnits(page, 20, searchTerm).pipe(
      map(response => ({
        options: response.items.map(unit => ({
          value: unit.symbol,
          label: `${unit.symbol} - ${unit.name['en'] || ''}`
        })),
        hasMore: response.$info.paging['total-pages'] > page + 1
      }))
    );
  };

  hasFieldError(fieldName: string): boolean {
    const control = this.form.get(fieldName);
    return !!(control && control.invalid && control.touched);
  }

  onCreateNewUnit(searchTerm: string): void {
    this.router.navigate(['/' + this.lang(), 'units', 'add'], { queryParams: { symbol: searchTerm } });
  }
}
```

```html
<form [formGroup]="form">
  <div class="mb-3">
    <label class="form-label">{{ 'common.fields.unitKey' | transloco }}</label>
    <app-reference-edit
      [inputFormControl]="form.get('unitRef')"
      placeholder="e.g., kg"
      [isInvalid]="hasFieldError('unitRef')"
      [dataSource]="unitsDataSource"
      [allowCreate]="true"
      (createNew)="onCreateNewUnit($event)">
    </app-reference-edit>
    @if (hasFieldError('unitRef')) {
      <div class="invalid-feedback d-block">{{ 'common.messages.requiredField' | transloco }}</div>
    }
  </div>
</form>
```

## 3. Localized String Field View (`app-localized-stringfield-view`)

For read-only/detail views:

```html
<app-localized-stringfield-view
  [values]="entity.name"
  [fieldLabel]="'Name'">
</app-localized-stringfield-view>
```

## 4. Reference Badge (`.ref-badge`)

For displaying reference IDs, keys, or symbols as styled badges:

```html
<!-- As link (include lang() prefix in route) -->
<a [routerLink]="['/' + lang(), 'currencies', key]" class="ref-badge">{{ key }}</a>

<!-- As static text -->
<span class="ref-badge">{{ value }}</span>
```
