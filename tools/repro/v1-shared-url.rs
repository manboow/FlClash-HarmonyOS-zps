use super::*;
use crate::health::StatusRanges;
use crate::{DelayTarget, DelayTest};

fn config(groups: &str) -> String {
    format!(
        "proxies: [{{name: a, type: direct}}, {{name: b, type: direct}}]\nproxy-groups:\n{groups}"
    )
}

fn row(name: &str, options: &str) -> String {
    format!("  - {{name: {name}, type: fallback, proxies: [a, b], url: '{TEST_URL}', {options}}}\n")
}

async fn check(rig: &Rig, name: &str) {
    rig.out
        .group(name)
        .unwrap()
        .own_check()
        .unwrap()
        .check(&rig.out)
        .await;
}

#[tokio::test(flavor = "multi_thread", worker_threads = 3)]
async fn guarded_pair_concurrent_shared_url_keeps_its_own_status_match() {
    let rig = Rig::new(&config(&row("AI-Guard", "expected-status: '204'")));
    rig.book.get("a").status.store(500, Ordering::SeqCst);
    for _ in 0..2 {
        check(&rig, "AI-Guard").await;
        assert_eq!(rig.leaf("AI-Guard"), "a");
        tokio::time::sleep(Duration::from_millis(5100)).await;
    }

    // Overwrite a's URL history between the scheduled probe recording its 204 mismatch
    // and returning to the round. Both writes come from real HTTP probes.
    let a_delay = |event: &CoreEvent| matches!(event, CoreEvent::Delay(delay) if delay.name == "a");
    let manual_start = Arc::new(tokio::sync::Notify::new());
    let (overwritten, ready) = std::sync::mpsc::channel();
    let enqueued = AtomicUsize::new(0);
    rig.events.on_enqueue(move |event| {
        if a_delay(event) && enqueued.fetch_add(1, Ordering::SeqCst) == 1 {
            overwritten.send(()).unwrap();
        }
    });
    let waiting = manual_start.clone();
    let first = AtomicBool::new(true);
    rig.events.on_publish(move |event| {
        if a_delay(event) && first.swap(false, Ordering::SeqCst) {
            waiting.notify_one();
            ready
                .recv_timeout(Duration::from_secs(10))
                .expect("concurrent result recorded");
        }
    });
    let out = rig.out.clone();
    let manual = tokio::spawn(async move {
        manual_start.notified().await;
        DelayTest::new(
            Some(out),
            key(TEST_URL),
            StatusRanges::parse("500").unwrap(),
            Duration::from_secs(5),
        )
        .run(&DelayTarget::Direct, "a")
        .await
    });
    check(&rig, "AI-Guard").await;
    assert!(manual.await.unwrap().value > 0);
    assert!(
        rig.out
            .node("a")
            .unwrap()
            .health()
            .alive_for(&key(TEST_URL))
    );
    assert_eq!(rig.leaf("AI-Guard"), "b");
}
