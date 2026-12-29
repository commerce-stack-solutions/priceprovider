import { Injectable, inject } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { CORE_APP_CONFIG } from 'core';
import { Channel, ChannelList } from '../../model/channel/channel.model';
import { MetaInfo } from '../../model/meta-info.model';
import { Observable } from 'rxjs';

@Injectable({ providedIn: 'root' })
export class ChannelsService {
  private http = inject(HttpClient);
  private coreConfig = inject(CORE_APP_CONFIG);

  getChannels(page: number, pageSize: number, sortBy?: string[], sortDirection?: string, query?: string): Observable<ChannelList> {
    let params = new HttpParams().set('page', page.toString()).set('page-size', pageSize.toString());
    if (sortBy && sortBy.length > 0) { sortBy.forEach(field => { params = params.append('sort-by', field); }); if (sortDirection) { params = params.set('sort-direction', sortDirection); } }
    if (query) { params = params.set('q', query); }
    return this.http.get<ChannelList>(`${this.coreConfig.apiBaseUrl}admin/api/channels`, { params });
  }
  getChannel(id: string): Observable<Channel> {
    return this.http.get<Channel>(`${this.coreConfig.apiBaseUrl}admin/api/channels/${encodeURIComponent(id)}`, { params: new HttpParams().set('$expand', '$includes,$info,$meta') });
  }
  getMeta(): Observable<MetaInfo> {
    return this.http.get<MetaInfo>(`${this.coreConfig.apiBaseUrl}admin/api/channels/$meta`);
  }
  createChannel(channel: Channel): Observable<Channel> { return this.http.post<Channel>(`${this.coreConfig.apiBaseUrl}admin/api/channels/create`, channel); }
  updateChannel(id: string, channel: Channel): Observable<Channel> { return this.http.put<Channel>(`${this.coreConfig.apiBaseUrl}admin/api/channels/${encodeURIComponent(id)}`, channel); }
  patchChannel(id: string, patch: any[]): Observable<Channel> { return this.http.patch<Channel>(`${this.coreConfig.apiBaseUrl}admin/api/channels/${encodeURIComponent(id)}`, patch, { headers: { 'Content-Type': 'application/json-patch+json' } }); }
  deleteChannel(id: string): Observable<void> { return this.http.delete<void>(`${this.coreConfig.apiBaseUrl}admin/api/channels/${encodeURIComponent(id)}`); }
  bulkDeleteChannels(ids: string[]): Observable<void> { return this.http.post<void>(`${this.coreConfig.apiBaseUrl}admin/api/channels/bulk-delete`, ids); }
}
