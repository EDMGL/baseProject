import { LightningElement, track, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { createRecord } from 'lightning/uiRecordApi';
import { loadScript } from 'lightning/platformResourceLoader';

export default class FileUploadComponent extends LightningElement {
    @api recordId;
    @track uploadedFiles = [];
    @track isUploading = false;
    @track acceptedFormats = '.jpg,.jpeg,.png,.gif,.pdf,.doc,.docx';

    // Dosya seçildiğinde
    handleUploadFinished(event) {
        const uploadedFiles = event.detail.files;
        this.uploadedFiles = uploadedFiles.map(file => ({
            Id: file.documentId,
            Name: file.name,
            ContentDocumentId: file.documentId
        }));
        
        this.showToast('Başarılı', uploadedFiles.length + ' dosya yüklendi', 'success');
    }

    // Yükleme başladığında
    handleUploadStart() {
        this.isUploading = true;
    }

    // Yükleme bittiğinde
    handleUploadComplete() {
        this.isUploading = false;
    }

    // Hata olduğunda
    handleUploadError(event) {
        this.isUploading = false;
        const error = event.detail.error;
        this.showToast('Hata', 'Dosya yüklenemedi: ' + error, 'error');
    }

    // Yüklenen dosyaları göster
    get hasUploadedFiles() {
        return this.uploadedFiles.length > 0;
    }

    // Dosya sil (ContentDocument silme örneği)
    handleDeleteFile(event) {
        const fileId = event.currentTarget.dataset.id;
        // Burada ContentDocument silme işlemi yapılabilir
        this.uploadedFiles = this.uploadedFiles.filter(file => file.Id !== fileId);
        this.showToast('Başarılı', 'Dosya silindi', 'success');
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
