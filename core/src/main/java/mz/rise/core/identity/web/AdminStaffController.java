package mz.rise.core.identity.web;

import java.net.URI;
import java.util.UUID;

import mz.rise.contract.api.AdminStaffApi;
import mz.rise.contract.model.StaffInvite;
import mz.rise.contract.model.StaffUpdate;
import mz.rise.contract.model.StaffUser;
import mz.rise.contract.model.StaffUserPage;
import mz.rise.core.identity.internal.staff.StaffDirectory;
import mz.rise.core.platform.api.security.Callers;
import mz.rise.core.platform.api.security.Permission;
import mz.rise.core.platform.api.security.RequiresPermission;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RestController;

/** Staff users and roles (ADM-2, screen A-23), platform admin only. */
@RestController
class AdminStaffController implements AdminStaffApi {

    private final StaffDirectory directory;
    private final ApiMapper mapper;

    AdminStaffController(StaffDirectory directory, ApiMapper mapper) {
        this.directory = directory;
        this.mapper = mapper;
    }

    @Override
    @RequiresPermission(Permission.STAFF_MANAGE)
    public ResponseEntity<StaffUserPage> listStaff(Integer page, Integer size, String q) {
        int p = page == null ? 0 : page;
        int s = size == null ? 20 : size;
        StaffDirectory.Page result = directory.list(p, s, q);
        return ResponseEntity.ok(new StaffUserPage()
                .items(result.items().stream().map(mapper::staff).toList())
                .page(p)
                .size(s)
                .total(result.total()));
    }

    @Override
    @RequiresPermission(Permission.STAFF_MANAGE)
    public ResponseEntity<StaffUser> inviteStaff(StaffInvite invite) {
        var member = directory.invite(invite.getEmail(), invite.getFirstName(), invite.getLastName(),
                ApiMapper.role(invite.getRole()), Callers.require());
        return ResponseEntity.created(URI.create("/api/v1/admin/staff/" + member.id())).body(mapper.staff(member));
    }

    @Override
    @RequiresPermission(Permission.STAFF_MANAGE)
    public ResponseEntity<StaffUser> getStaff(UUID id) {
        return ResponseEntity.ok(mapper.staff(directory.get(id)));
    }

    @Override
    @RequiresPermission(Permission.STAFF_MANAGE)
    public ResponseEntity<StaffUser> updateStaff(UUID id, StaffUpdate update) {
        var member = directory.update(id, ApiMapper.role(update.getRole()), update.getActive(), update.getVersion(),
                update.getReason().trim(), Callers.require());
        return ResponseEntity.ok(mapper.staff(member));
    }
}
