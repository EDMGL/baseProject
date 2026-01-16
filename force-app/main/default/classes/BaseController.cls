
public with sharing class BaseController {
    
    // Tek bir kayıt getirir, record detay sayfalarında kullanılabilir
    @AuraEnabled(cacheable=true)
    public static Account getSingleRecord(Id recordId) {
        try {
            Account acc = [SELECT Id, Name, Phone, Email__c, Industry 
                          FROM Account 
                          WHERE Id = :recordId 
                          LIMIT 1];
            return acc;
        } catch (Exception e) {
            throw new AuraHandledException('Kayıt bulunamadı: ' + e.getMessage());
        }
    }
    

     // Tüm kayıtları liste olarak getirir
   
    @AuraEnabled(cacheable=true)
    public static List<Account> getAllRecords() {
        try {
            List<Account> accList = [SELECT Id, Name, Phone, Industry, CreatedDate 
                                     FROM Account 
                                     ORDER BY CreatedDate DESC 
                                     LIMIT 100];
            return accList;
        } catch (Exception e) {
            throw new AuraHandledException('Kayıtlar getirilemedi: ' + e.getMessage());
        }
    }
    
    // Belirli bir koşula göre kayıtları getirir, filtreleme yaparken kullanılabilir
    @AuraEnabled(cacheable=true)
    public static List<Account> getRecordsByCondition(String industry) {
        try {
            String query = 'SELECT Id, Name, Phone, Industry FROM Account WHERE Industry = :industry LIMIT 50';
            List<Account> accList = Database.query(query);
            return accList;
        } catch (Exception e) {
            throw new AuraHandledException('Filtreleme yapılamadı: ' + e.getMessage());
        }
    }
    
    // Dropdown için picklist değerlerini getirir, combobox veya select için kullanılabilir
    @AuraEnabled(cacheable=true)
    public static List<Map<String, String>> getPicklistValues(String objectName, String fieldName) {
        try {
            List<Map<String, String>> options = new List<Map<String, String>>();
            Schema.SObjectType sObjType = Schema.getGlobalDescribe().get(objectName);
            Schema.DescribeSObjectResult describeResult = sObjType.getDescribe();
            Schema.DescribeFieldResult fieldResult = describeResult.fields.getMap().get(fieldName).getDescribe();
            
            for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
                if (entry.isActive()) {
                    Map<String, String> option = new Map<String, String>();
                    option.put('label', entry.getLabel());
                    option.put('value', entry.getValue());
                    options.add(option);
                }
            }
            return options;
        } catch (Exception e) {
            throw new AuraHandledException('Picklist değerleri alınamadı: ' + e.getMessage());
        }
    }
    
    // Lookup alanı için kayıtları getirir, lookup component'lerde kullanılabilir
    @AuraEnabled(cacheable=true)
    public static List<Map<String, String>> getLookupRecords(String searchTerm, String objectName) {
        try {
            List<Map<String, String>> results = new List<Map<String, String>>();
            String searchKey = '%' + searchTerm + '%';
            
            String query = 'SELECT Id, Name FROM ' + objectName + 
                          ' WHERE Name LIKE :searchKey ORDER BY Name LIMIT 20';
            List<SObject> records = Database.query(query);
            
            for (SObject rec : records) {
                Map<String, String> item = new Map<String, String>();
                item.put('Id', (String)rec.get('Id'));
                item.put('Name', (String)rec.get('Name'));
                results.add(item);
            }
            return results;
        } catch (Exception e) {
            throw new AuraHandledException('Arama yapılamadı: ' + e.getMessage());
        }
    }
    
    // Sadece bir alanın değerini getirir, tek bir bilgi gösterirken kullanılabilir
    @AuraEnabled(cacheable=true)
    public static String getFieldValue(Id recordId, String fieldName) {
        try {
            String objectName = recordId.getSObjectType().getDescribe().getName();
            String query = 'SELECT ' + fieldName + ' FROM ' + objectName + 
                          ' WHERE Id = :recordId LIMIT 1';
            SObject rec = Database.query(query);
            return String.valueOf(rec.get(fieldName));
        } catch (Exception e) {
            throw new AuraHandledException('Değer alınamadı: ' + e.getMessage());
        }
    }
    
    // Birden fazla koşula göre kayıt getirir, kompleks filtreleme yaparken kullanılabilir
    @AuraEnabled(cacheable=true)
    public static List<Account> getRecordsByMultipleConditions(String industry, Integer minEmployees) {
        try {
            List<Account> accList = [SELECT Id, Name, Industry, NumberOfEmployees 
                                     FROM Account 
                                     WHERE Industry = :industry 
                                     AND NumberOfEmployees >= :minEmployees 
                                     ORDER BY Name 
                                     LIMIT 50];
            return accList;
        } catch (Exception e) {
            throw new AuraHandledException('Kayıtlar getirilemedi: ' + e.getMessage());
        }
    }
    
    // Yeni kayıt oluşturur, form submit edildiğinde kullanılabilir
    @AuraEnabled
    public static Id createRecord(String accName, String accPhone, String accIndustry) {
        try {
            Account acc = new Account();
            acc.Name = accName;
            acc.Phone = accPhone;
            acc.Industry = accIndustry;
            
            insert acc;
            return acc.Id;
        } catch (Exception e) {
            throw new AuraHandledException('Kayıt oluşturulamadı: ' + e.getMessage());
        }
    }
    
    // Kayıt günceller, edit form'larda kullanılabilir
    @AuraEnabled
    public static Boolean updateRecord(Id recordId, String accName, String accPhone) {
        try {
            Account acc = new Account();
            acc.Id = recordId;
            acc.Name = accName;
            acc.Phone = accPhone;
            
            update acc;
            return true;
        } catch (Exception e) {
            throw new AuraHandledException('Kayıt güncellenemedi: ' + e.getMessage());
        }
    }
    
    // Kayıt siler, delete butonlarında kullanılabilir
    @AuraEnabled
    public static Boolean deleteRecord(Id recordId) {
        try {
            Account acc = new Account(Id = recordId);
            delete acc;
            return true;
        } catch (Exception e) {
            throw new AuraHandledException('Kayıt silinemedi: ' + e.getMessage());
        }
    }
    
    // Toplu kayıt oluşturur, birden fazla kayıt eklerken kullanılabilir
    @AuraEnabled
    public static Integer createBulkRecords(List<Account> accountList) {
        try {
            List<Database.SaveResult> results = Database.insert(accountList, false);
            Integer successCount = 0;
            
            for (Database.SaveResult result : results) {
                if (result.isSuccess()) {
                    successCount++;
                }
            }
            return successCount;
        } catch (Exception e) {
            throw new AuraHandledException('Toplu kayıt oluşturulamadı: ' + e.getMessage());
        }
    }
    
    // Aggregate sonuçları getirir (COUNT, SUM, AVG gibi), istatistik gösterirken kullanılabilir
    @AuraEnabled(cacheable=true)
    public static Map<String, Integer> getAggregateResults() {
        try {
            Map<String, Integer> results = new Map<String, Integer>();
            
            AggregateResult[] groupedResults = [SELECT Industry, COUNT(Id) total 
                                                 FROM Account 
                                                 WHERE Industry != null 
                                                 GROUP BY Industry 
                                                 LIMIT 10];
            
            for (AggregateResult ar : groupedResults) {
                String industry = (String)ar.get('Industry');
                Integer total = (Integer)ar.get('total');
                results.put(industry, total);
            }
            
            return results;
        } catch (Exception e) {
            throw new AuraHandledException('İstatistikler alınamadı: ' + e.getMessage());
        }
    }
    
    // Sayfalama için kayıtları getirir, pagination yaparken kullanılabilir
    @AuraEnabled(cacheable=true)
    public static List<Account> getRecordsWithPagination(Integer pageSize, Integer pageNumber) {
        try {
            Integer offset = (pageNumber - 1) * pageSize;
            
            List<Account> accList = [SELECT Id, Name, Phone, Industry 
                                     FROM Account 
                                     ORDER BY Name 
                                     LIMIT :pageSize 
                                     OFFSET :offset];
            return accList;
        } catch (Exception e) {
            throw new AuraHandledException('Sayfalama yapılamadı: ' + e.getMessage());
        }
    }
    
    // Toplam kayıt sayısını getirir, pagination için toplam sayfa sayısını hesaplarken kullanılabilir
    @AuraEnabled(cacheable=true)
    public static Integer getTotalRecordCount() {
        try {
            Integer count = [SELECT COUNT() FROM Account];
            return count;
        } catch (Exception e) {
            throw new AuraHandledException('Kayıt sayısı alınamadı: ' + e.getMessage());
        }
    }
    
    // İlişkili kayıtları getirir (Parent-Child), related list gösterirken kullanılabilir
    @AuraEnabled(cacheable=true)
    public static List<Contact> getRelatedRecords(Id accountId) {
        try {
            List<Contact> contactList = [SELECT Id, Name, Email, Phone 
                                         FROM Contact 
                                         WHERE AccountId = :accountId 
                                         ORDER BY Name];
            return contactList;
        } catch (Exception e) {
            throw new AuraHandledException('İlişkili kayıtlar getirilemedi: ' + e.getMessage());
        }
    }
    
    // Arama yapar, search box'larda kullanılabilir
    @AuraEnabled(cacheable=true)
    public static List<Account> searchRecords(String searchTerm) {
        try {
            String searchKey = '%' + searchTerm + '%';
            List<Account> accList = [SELECT Id, Name, Phone, Industry 
                                     FROM Account 
                                     WHERE Name LIKE :searchKey 
                                     OR Phone LIKE :searchKey 
                                     ORDER BY Name 
                                     LIMIT 20];
            return accList;
        } catch (Exception e) {
            throw new AuraHandledException('Arama yapılamadı: ' + e.getMessage());
        }
    }
    
    // Tarih aralığına göre kayıtları getirir, date range picker ile kullanılabilir
    @AuraEnabled(cacheable=true)
    public static List<Account> getRecordsByDateRange(Date startDate, Date endDate) {
        try {
            List<Account> accList = [SELECT Id, Name, CreatedDate 
                                     FROM Account 
                                     WHERE CreatedDate >= :startDate 
                                     AND CreatedDate <= :endDate 
                                     ORDER BY CreatedDate DESC];
            return accList;
        } catch (Exception e) {
            throw new AuraHandledException('Tarih aralığı sorgusu yapılamadı: ' + e.getMessage());
        }
    }
    
    // Checkbox veya boolean alan kontrolü yapar, checkbox durumuna göre işlem yaparken kullanılabilir
    @AuraEnabled(cacheable=true)
    public static Boolean getBooleanFieldValue(Id recordId, String fieldName) {
        try {
            String objectName = recordId.getSObjectType().getDescribe().getName();
            String query = 'SELECT ' + fieldName + ' FROM ' + objectName + 
                          ' WHERE Id = :recordId LIMIT 1';
            SObject rec = Database.query(query);
            return (Boolean)rec.get(fieldName);
        } catch (Exception e) {
            throw new AuraHandledException('Boolean değer alınamadı: ' + e.getMessage());
        }
    }
    
    // User bilgilerini getirir, current user bilgilerini gösterirken kullanılabilir
    @AuraEnabled(cacheable=true)
    public static User getCurrentUser() {
        try {
            User u = [SELECT Id, Name, Email, Profile.Name 
                      FROM User 
                      WHERE Id = :UserInfo.getUserId() 
                      LIMIT 1];
            return u;
        } catch (Exception e) {
            throw new AuraHandledException('Kullanıcı bilgileri alınamadı: ' + e.getMessage());
        }
    }
}
