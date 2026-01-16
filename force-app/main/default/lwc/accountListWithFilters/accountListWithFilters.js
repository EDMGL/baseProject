import { LightningElement, wire, track } from 'lwc';
import getAllRecords from '@salesforce/apex/BaseController.getAllRecords';
import getRecordsByCondition from '@salesforce/apex/BaseController.getRecordsByCondition';
import getPicklistValues from '@salesforce/apex/BaseController.getPicklistValues';
import searchRecords from '@salesforce/apex/BaseController.searchRecords';

export default class AccountListWithFilters extends LightningElement {
    @track accounts = [];
    @track filteredAccounts = [];
    @track industryOptions = [];
    @track searchTerm = '';
    @track selectedIndustry = '';
    @track isLoading = false;

    // Industry picklist değerlerini yükle
    @wire(getPicklistValues, { objectName: 'Account', fieldName: 'Industry' })
    wiredIndustryOptions({ error, data }) {
        if (data) {
            this.industryOptions = data.map(item => ({
                label: item.label,
                value: item.value
            }));
        } else if (error) {
            console.error('Picklist değerleri yüklenemedi:', error);
        }
    }

    // Tüm kayıtları yükle
    @wire(getAllRecords)
    wiredAccounts({ error, data }) {
        if (data) {
            this.accounts = data;
            this.filteredAccounts = data;
        } else if (error) {
            console.error('Kayıtlar yüklenemedi:', error);
        }
    }

    // Industry filtresini değiştir
    handleIndustryChange(event) {
        this.selectedIndustry = event.detail.value;
        this.applyFilters();
    }

    // Arama terimini değiştir
    handleSearchChange(event) {
        this.searchTerm = event.target.value;
        this.applyFilters();
    }

    // Filtreleri uygula
    applyFilters() {
        this.isLoading = true;
        
        if (this.selectedIndustry && !this.searchTerm) {
            // Sadece industry filtresi
            getRecordsByCondition({ industry: this.selectedIndustry })
                .then(result => {
                    this.filteredAccounts = result;
                    this.isLoading = false;
                })
                .catch(error => {
                    console.error('Filtreleme hatası:', error);
                    this.isLoading = false;
                });
        } else if (this.searchTerm) {
            // Arama yap
            searchRecords({ searchTerm: this.searchTerm })
                .then(result => {
                    // Industry filtresi de varsa ona göre filtrele
                    if (this.selectedIndustry) {
                        this.filteredAccounts = result.filter(acc => acc.Industry === this.selectedIndustry);
                    } else {
                        this.filteredAccounts = result;
                    }
                    this.isLoading = false;
                })
                .catch(error => {
                    console.error('Arama hatası:', error);
                    this.isLoading = false;
                });
        } else {
            // Filtre yok, tüm kayıtları göster
            this.filteredAccounts = this.accounts;
            this.isLoading = false;
        }
    }

    // Filtreleri temizle
    clearFilters() {
        this.selectedIndustry = '';
        this.searchTerm = '';
        this.filteredAccounts = this.accounts;
        this.template.querySelector('lightning-input').value = '';
    }
}
