let _adminInfo: Object | null = null

export function getAdminInfo(): Object | null {
  return _adminInfo
}

export function setAdminInfo(data: Object | null): void {
  _adminInfo = data
}
