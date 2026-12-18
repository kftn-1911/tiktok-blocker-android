package blocker;

import android.app.Activity;
import android.app.admin.DevicePolicyManager;
import android.content.ComponentName;
import android.content.Intent;
import android.os.Bundle;
import android.view.Gravity;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.TextView;

public class MainActivity extends Activity {
    private TextView status;
    private Button button;
    private ComponentName admin;

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        admin = new ComponentName(this, AdminReceiver.class);
        int pad = (int) (24 * getResources().getDisplayMetrics().density);

        LinearLayout layout = new LinearLayout(this);
        layout.setOrientation(LinearLayout.VERTICAL);
        layout.setGravity(Gravity.CENTER);
        layout.setPadding(pad, pad, pad, pad);

        status = new TextView(this);
        status.setTextSize(20);
        status.setGravity(Gravity.CENTER);
        status.setPadding(0, 0, 0, pad);
        layout.addView(status);

        button = new Button(this);
        button.setText("Turn on protection");
        button.setOnClickListener(v -> startActivity(
                new Intent(DevicePolicyManager.ACTION_ADD_DEVICE_ADMIN)
                        .putExtra(DevicePolicyManager.EXTRA_DEVICE_ADMIN, admin)
                        .putExtra(DevicePolicyManager.EXTRA_ADD_EXPLANATION,
                                getString(R.string.admin_description))));
        layout.addView(button);
        setContentView(layout);
    }

    @Override
    protected void onResume() {
        super.onResume();
        boolean on = getSystemService(DevicePolicyManager.class).isAdminActive(admin);
        status.setText(on
                ? "Protection is ON.\n\nTikTok is blocked. To undo this, turn off TikTok Blocker under device admin apps in Settings, then uninstall it."
                : "Protection is OFF.\n\nTurn it on so this blocker can't be uninstalled and replaced by TikTok.");
        button.setVisibility(on ? Button.GONE : Button.VISIBLE);
    }
}
