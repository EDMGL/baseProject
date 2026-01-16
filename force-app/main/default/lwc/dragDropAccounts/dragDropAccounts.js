import { LightningElement, wire, track } from 'lwc';
import getAllRecords from '@salesforce/apex/BaseController.getAllRecords';
import updateRecord from '@salesforce/apex/BaseController.updateRecord';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class DragDropAccounts extends LightningElement {
    @track accounts = [];
    @track draggedAccount = null;
    @track isLoading = false;

    // Tüm kayıtları yükle
    @wire(getAllRecords)
    wiredAccounts({ error, data }) {
        if (data) {
            this.accounts = data.map(acc => ({
                ...acc,
                displayOrder: this.accounts.length
            }));
        } else if (error) {
            console.error('Kayıtlar yüklenemedi:', error);
            this.showToast('Hata', 'Kayıtlar yüklenemedi', 'error');
        }
    }

    // Drag başladığında
    handleDragStart(event) {
        const accountId = event.currentTarget.dataset.id;
        this.draggedAccount = this.accounts.find(acc => acc.Id === accountId);
        event.dataTransfer.effectAllowed = 'move';
    }

    // Drag over olduğunda
    handleDragOver(event) {
        event.preventDefault();
        event.dataTransfer.dropEffect = 'move';
        event.currentTarget.classList.add('drag-over');
    }

    // Drag leave olduğunda
    handleDragLeave(event) {
        event.currentTarget.classList.remove('drag-over');
    }

    // Drop olduğunda
    handleDrop(event) {
        event.preventDefault();
        event.currentTarget.classList.remove('drag-over');
        
        const targetAccountId = event.currentTarget.dataset.id;
        const targetAccount = this.accounts.find(acc => acc.Id === targetAccountId);
        
        if (this.draggedAccount && targetAccount && this.draggedAccount.Id !== targetAccount.Id) {
            // Sıralamayı değiştir
            const draggedIndex = this.accounts.findIndex(acc => acc.Id === this.draggedAccount.Id);
            const targetIndex = this.accounts.findIndex(acc => acc.Id === targetAccountId);
            
            // Array'den çıkar ve yeni pozisyona ekle
            const [removed] = this.accounts.splice(draggedIndex, 1);
            this.accounts.splice(targetIndex, 0, removed);
            
            // Yeni sıralamayı kaydet (isteğe bağlı - eğer sıralama alanı varsa)
            this.saveOrder();
        }
        
        this.draggedAccount = null;
    }

    // Sıralamayı kaydet (örnek - gerçek projede sıralama alanı olabilir)
    saveOrder() {
        // Bu örnekte sadece toast gösteriyoruz
        // Gerçek projede burada updateRecord çağrılabilir
        this.showToast('Başarılı', 'Sıralama güncellendi', 'success');
    }

    // Toast mesajı göster
    showToast(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(evt);
    }
}
