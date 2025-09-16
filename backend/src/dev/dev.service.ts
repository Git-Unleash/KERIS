import { Injectable } from '@nestjs/common';
import { Admin } from './dev.entity';


@Injectable()
export class AdminsService {
  private admins: Admin[] = [];
  private counter = 1;

  findAll(): Admin[] {
    return this.admins;
  }

  create(admin: Omit<Admin, 'id'>): Admin {
    const newAdmin = { id: this.counter++, ...admin };
    this.admins.push(newAdmin);
    return newAdmin;
  }

  delete(id: number) {
    const before = this.admins.length;
    this.admins = this.admins.filter((a) => a.id !== id);
    return { success: this.admins.length < before };
  }
}
