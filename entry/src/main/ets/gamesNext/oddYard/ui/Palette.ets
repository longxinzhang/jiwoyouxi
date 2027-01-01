export class P {
  static paper(dark: boolean): string { return dark ? '#171E1C' : '#FFF4E4'; }
  static tile(dark: boolean): string { return dark ? '#29332E' : '#FFFCF3'; }
  static line(dark: boolean): string { return dark ? '#4B6152' : '#D4E1C6'; }
  static ink(dark: boolean): string { return dark ? '#F6ECD8' : '#324C40'; }
  static soft(dark: boolean): string { return dark ? '#B1C3B3' : '#5C705F'; }
  static pine(dark: boolean): string { return dark ? '#AAD8B4' : '#28745D'; }
  static fern(dark: boolean): string { return dark ? '#34463C' : '#E8EFDD'; }
  static amber(dark: boolean): string { return dark ? '#EDC995' : '#955425'; }
  static art(name: string): string { return 'gamesNext/oddYard/art/' + name + '.svg'; }
  static icon(name: string, light: boolean): string { return P.art('ui_' + name + (light ? '_light' : '')); }
}
